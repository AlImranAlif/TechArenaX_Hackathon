-- Keep the shift lifecycle from claiming publication unless an approved
-- schedule proposal has been published for that same tenant and shift.
ALTER TABLE "Shift"
  ADD CONSTRAINT "Shift_published_at_required_check"
  CHECK ("status" <> 'PUBLISHED' OR "publishedAt" IS NOT NULL);

CREATE FUNCTION require_published_schedule_for_shift() RETURNS trigger AS $$
BEGIN
  IF NEW."status" = 'PUBLISHED' AND NOT EXISTS (
    SELECT 1 FROM "ScheduleProposal"
    WHERE "organizationId" = NEW."organizationId"
      AND "shiftId" = NEW."id"
      AND "status" = 'PUBLISHED'
  ) THEN
    RAISE EXCEPTION 'A shift requires a published, approved schedule proposal before publication';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER "Shift_require_published_schedule"
  BEFORE INSERT OR UPDATE OF "status", "publishedAt", "organizationId"
  ON "Shift"
  FOR EACH ROW EXECUTE FUNCTION require_published_schedule_for_shift();
