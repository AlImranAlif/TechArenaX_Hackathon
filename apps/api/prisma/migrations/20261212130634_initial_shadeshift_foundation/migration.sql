-- CreateEnum
CREATE TYPE "OrganizationStatus" AS ENUM ('ACTIVE', 'SUSPENDED');

-- CreateEnum
CREATE TYPE "UserStatus" AS ENUM ('ACTIVE', 'DEACTIVATED');

-- CreateEnum
CREATE TYPE "MembershipStatus" AS ENUM ('INVITED', 'ACTIVE', 'SUSPENDED');

-- CreateEnum
CREATE TYPE "FacilityStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "WorkZoneStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "WorkerStatus" AS ENUM ('ACTIVE', 'INACTIVE');

-- CreateEnum
CREATE TYPE "AcclimatizationPhase" AS ENUM ('UNKNOWN', 'NOT_ACCLIMATIZED', 'IN_PROGRESS', 'ACCLIMATIZED');

-- CreateEnum
CREATE TYPE "TaskIntensity" AS ENUM ('LIGHT', 'MODERATE', 'HEAVY', 'VERY_HEAVY');

-- CreateEnum
CREATE TYPE "EnvironmentalMetric" AS ENUM ('WBGT', 'AIR_TEMPERATURE', 'NATURAL_WET_BULB_TEMPERATURE', 'GLOBE_TEMPERATURE', 'RELATIVE_HUMIDITY', 'WIND_SPEED', 'SOLAR_RADIATION');

-- CreateEnum
CREATE TYPE "EnvironmentalUnit" AS ENUM ('CELSIUS', 'PERCENT', 'METERS_PER_SECOND', 'WATTS_PER_SQUARE_METER');

-- CreateEnum
CREATE TYPE "MeasurementClassification" AS ENUM ('MEASURED', 'ESTIMATED');

-- CreateEnum
CREATE TYPE "MeasurementSourceType" AS ENUM ('INSTRUMENT', 'MANUAL', 'WEATHER_SERVICE', 'IMPORTED');

-- CreateEnum
CREATE TYPE "MeasurementQuality" AS ENUM ('HIGH', 'ACCEPTABLE', 'LOW', 'INVALID', 'UNKNOWN');

-- CreateEnum
CREATE TYPE "RiskLevel" AS ENUM ('UNKNOWN', 'LOW', 'MODERATE', 'HIGH', 'EXTREME');

-- CreateEnum
CREATE TYPE "WbgtProvenance" AS ENUM ('MEASURED', 'ESTIMATED', 'UNAVAILABLE');

-- CreateEnum
CREATE TYPE "ShiftStatus" AS ENUM ('DRAFT', 'READY', 'PUBLISHED', 'COMPLETED', 'CANCELLED');

-- CreateEnum
CREATE TYPE "ScheduleProposalStatus" AS ENUM ('DRAFT', 'IN_REVIEW', 'APPROVED', 'PUBLISHED', 'REJECTED', 'SUPERSEDED');

-- CreateEnum
CREATE TYPE "SafetyActionType" AS ENUM ('HYDRATION', 'REST_BREAK', 'COOLING', 'PERSONAL_PROTECTIVE_EQUIPMENT', 'MONITORING', 'TRAINING', 'OTHER');

-- CreateEnum
CREATE TYPE "SafetyActionStatus" AS ENUM ('OPEN', 'IN_PROGRESS', 'COMPLETED', 'VERIFIED', 'WAIVED');

-- CreateEnum
CREATE TYPE "CheckInStatus" AS ENUM ('CLEARED', 'RESTRICTIONS_REPORTED', 'SYMPTOMS_REPORTED', 'ESCALATED');

-- CreateEnum
CREATE TYPE "IncidentType" AS ENUM ('HEAT_ILLNESS', 'NEAR_MISS', 'EQUIPMENT_FAILURE', 'OTHER');

-- CreateEnum
CREATE TYPE "IncidentSeverity" AS ENUM ('NEAR_MISS', 'MINOR', 'MODERATE', 'SERIOUS', 'CRITICAL');

-- CreateEnum
CREATE TYPE "IncidentStatus" AS ENUM ('REPORTED', 'UNDER_REVIEW', 'ACTION_REQUIRED', 'CLOSED');

-- CreateEnum
CREATE TYPE "AuditAction" AS ENUM ('CREATE', 'UPDATE', 'DELETE', 'APPROVE', 'PUBLISH', 'LOGIN', 'EXPORT');

-- CreateTable
CREATE TABLE "Organization" (
    "id" UUID NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "slug" VARCHAR(100) NOT NULL,
    "timeZone" VARCHAR(64) NOT NULL DEFAULT 'UTC',
    "status" "OrganizationStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Organization_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "User" (
    "id" UUID NOT NULL,
    "email" VARCHAR(320) NOT NULL,
    "displayName" VARCHAR(160) NOT NULL,
    "externalAuthId" VARCHAR(255),
    "status" "UserStatus" NOT NULL DEFAULT 'ACTIVE',
    "lastLoginAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "OrganizationMembership" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "roleId" UUID NOT NULL,
    "status" "MembershipStatus" NOT NULL DEFAULT 'INVITED',
    "invitedAt" TIMESTAMPTZ(6),
    "joinedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "OrganizationMembership_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Role" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "name" VARCHAR(80) NOT NULL,
    "description" VARCHAR(500),
    "isSystem" BOOLEAN NOT NULL DEFAULT false,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Role_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Permission" (
    "id" UUID NOT NULL,
    "code" VARCHAR(120) NOT NULL,
    "description" VARCHAR(500),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Permission_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RolePermission" (
    "organizationId" UUID NOT NULL,
    "roleId" UUID NOT NULL,
    "permissionId" UUID NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "RolePermission_pkey" PRIMARY KEY ("organizationId","roleId","permissionId")
);

-- CreateTable
CREATE TABLE "Facility" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "code" VARCHAR(80) NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "address" VARCHAR(500),
    "timeZone" VARCHAR(64) NOT NULL,
    "status" "FacilityStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Facility_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WorkZone" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "code" VARCHAR(80) NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "description" VARCHAR(500),
    "status" "WorkZoneStatus" NOT NULL DEFAULT 'ACTIVE',
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "WorkZone_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Worker" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "facilityId" UUID,
    "homeZoneId" UUID,
    "employeeCode" VARCHAR(80),
    "displayName" VARCHAR(160) NOT NULL,
    "jobTitle" VARCHAR(120),
    "status" "WorkerStatus" NOT NULL DEFAULT 'ACTIVE',
    "hiredAt" DATE,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Worker_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WorkerAcclimatizationRecord" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "workerId" UUID NOT NULL,
    "recordedByMembershipId" UUID,
    "phase" "AcclimatizationPhase" NOT NULL DEFAULT 'UNKNOWN',
    "effectiveFrom" DATE NOT NULL,
    "effectiveTo" DATE,
    "source" VARCHAR(160) NOT NULL,
    "notes" VARCHAR(2000),
    "recordedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "WorkerAcclimatizationRecord_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Task" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "defaultZoneId" UUID,
    "code" VARCHAR(80) NOT NULL,
    "name" VARCHAR(160) NOT NULL,
    "description" VARCHAR(1000),
    "intensity" "TaskIntensity" NOT NULL,
    "minimumCrew" INTEGER NOT NULL DEFAULT 1,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Task_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EnvironmentalMeasurement" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "zoneId" UUID,
    "recordedByMembershipId" UUID,
    "metric" "EnvironmentalMetric" NOT NULL,
    "value" DECIMAL(12,4) NOT NULL,
    "unit" "EnvironmentalUnit" NOT NULL,
    "classification" "MeasurementClassification" NOT NULL,
    "sourceType" "MeasurementSourceType" NOT NULL,
    "sourceName" VARCHAR(160) NOT NULL,
    "sourceReference" VARCHAR(255),
    "quality" "MeasurementQuality" NOT NULL DEFAULT 'UNKNOWN',
    "observedAt" TIMESTAMPTZ(6) NOT NULL,
    "recordedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "rawPayload" JSONB,
    "notes" VARCHAR(2000),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "EnvironmentalMeasurement_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "HeatRiskAssessment" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "zoneId" UUID NOT NULL,
    "wbgtMeasurementId" UUID,
    "createdByMembershipId" UUID,
    "riskLevel" "RiskLevel" NOT NULL,
    "wbgtProvenance" "WbgtProvenance" NOT NULL DEFAULT 'UNAVAILABLE',
    "wbgtValueCelsius" DECIMAL(7,3),
    "assessedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "assessmentVersion" VARCHAR(80) NOT NULL,
    "safetyRuleVersion" VARCHAR(80) NOT NULL,
    "inputSnapshot" JSONB NOT NULL,
    "recommendation" JSONB,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "HeatRiskAssessment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Shift" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "createdByMembershipId" UUID,
    "name" VARCHAR(160) NOT NULL,
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "endsAt" TIMESTAMPTZ(6) NOT NULL,
    "timeZone" VARCHAR(64) NOT NULL,
    "status" "ShiftStatus" NOT NULL DEFAULT 'DRAFT',
    "publishedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Shift_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ScheduleProposal" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "shiftId" UUID NOT NULL,
    "proposedByMembershipId" UUID NOT NULL,
    "reviewedByMembershipId" UUID,
    "approvedByMembershipId" UUID,
    "revision" INTEGER NOT NULL DEFAULT 1,
    "status" "ScheduleProposalStatus" NOT NULL DEFAULT 'DRAFT',
    "algorithmVersion" VARCHAR(80) NOT NULL,
    "safetyRuleVersion" VARCHAR(80) NOT NULL,
    "inputSnapshot" JSONB NOT NULL,
    "resultSummary" JSONB,
    "reviewedAt" TIMESTAMPTZ(6),
    "approvedAt" TIMESTAMPTZ(6),
    "publishedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "ScheduleProposal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ScheduleAssignment" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "proposalId" UUID NOT NULL,
    "shiftId" UUID NOT NULL,
    "workerId" UUID NOT NULL,
    "taskId" UUID NOT NULL,
    "zoneId" UUID NOT NULL,
    "startsAt" TIMESTAMPTZ(6) NOT NULL,
    "endsAt" TIMESTAMPTZ(6) NOT NULL,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ScheduleAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "SafetyAction" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "shiftId" UUID,
    "assignmentId" UUID,
    "workerId" UUID,
    "zoneId" UUID,
    "verifiedByMembershipId" UUID,
    "type" "SafetyActionType" NOT NULL,
    "status" "SafetyActionStatus" NOT NULL DEFAULT 'OPEN',
    "title" VARCHAR(180) NOT NULL,
    "instructions" VARCHAR(2000),
    "dueAt" TIMESTAMPTZ(6),
    "completedAt" TIMESTAMPTZ(6),
    "verifiedAt" TIMESTAMPTZ(6),
    "evidence" JSONB,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "SafetyAction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WorkerCheckIn" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "workerId" UUID NOT NULL,
    "shiftId" UUID,
    "zoneId" UUID,
    "status" "CheckInStatus" NOT NULL,
    "symptoms" JSONB,
    "notes" VARCHAR(2000),
    "checkedInAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "WorkerCheckIn_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Incident" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "facilityId" UUID NOT NULL,
    "zoneId" UUID,
    "workerId" UUID,
    "shiftId" UUID,
    "reportedByMembershipId" UUID,
    "type" "IncidentType" NOT NULL,
    "severity" "IncidentSeverity" NOT NULL,
    "status" "IncidentStatus" NOT NULL DEFAULT 'REPORTED',
    "occurredAt" TIMESTAMPTZ(6) NOT NULL,
    "reportedAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "description" VARCHAR(4000) NOT NULL,
    "details" JSONB,
    "resolution" VARCHAR(4000),
    "closedAt" TIMESTAMPTZ(6),
    "createdAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMPTZ(6) NOT NULL,

    CONSTRAINT "Incident_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" UUID NOT NULL,
    "organizationId" UUID NOT NULL,
    "actorMembershipId" UUID,
    "action" "AuditAction" NOT NULL,
    "entityType" VARCHAR(120) NOT NULL,
    "entityId" UUID,
    "changes" JSONB,
    "requestId" VARCHAR(160),
    "occurredAt" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Organization_slug_key" ON "Organization"("slug");

-- CreateIndex
CREATE INDEX "Organization_status_idx" ON "Organization"("status");

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE UNIQUE INDEX "User_externalAuthId_key" ON "User"("externalAuthId");

-- CreateIndex
CREATE INDEX "OrganizationMembership_organizationId_roleId_idx" ON "OrganizationMembership"("organizationId", "roleId");

-- CreateIndex
CREATE INDEX "OrganizationMembership_userId_status_idx" ON "OrganizationMembership"("userId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "OrganizationMembership_organizationId_id_key" ON "OrganizationMembership"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "OrganizationMembership_organizationId_userId_key" ON "OrganizationMembership"("organizationId", "userId");

-- CreateIndex
CREATE INDEX "Role_organizationId_idx" ON "Role"("organizationId");

-- CreateIndex
CREATE UNIQUE INDEX "Role_organizationId_id_key" ON "Role"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Role_organizationId_name_key" ON "Role"("organizationId", "name");

-- CreateIndex
CREATE UNIQUE INDEX "Permission_code_key" ON "Permission"("code");

-- CreateIndex
CREATE INDEX "RolePermission_permissionId_idx" ON "RolePermission"("permissionId");

-- CreateIndex
CREATE INDEX "Facility_organizationId_status_idx" ON "Facility"("organizationId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "Facility_organizationId_id_key" ON "Facility"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Facility_organizationId_code_key" ON "Facility"("organizationId", "code");

-- CreateIndex
CREATE INDEX "WorkZone_organizationId_facilityId_status_idx" ON "WorkZone"("organizationId", "facilityId", "status");

-- CreateIndex
CREATE UNIQUE INDEX "WorkZone_organizationId_id_key" ON "WorkZone"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "WorkZone_organizationId_id_facilityId_key" ON "WorkZone"("organizationId", "id", "facilityId");

-- CreateIndex
CREATE UNIQUE INDEX "WorkZone_organizationId_facilityId_code_key" ON "WorkZone"("organizationId", "facilityId", "code");

-- CreateIndex
CREATE INDEX "Worker_organizationId_status_idx" ON "Worker"("organizationId", "status");

-- CreateIndex
CREATE INDEX "Worker_organizationId_facilityId_idx" ON "Worker"("organizationId", "facilityId");

-- CreateIndex
CREATE UNIQUE INDEX "Worker_organizationId_id_key" ON "Worker"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Worker_organizationId_employeeCode_key" ON "Worker"("organizationId", "employeeCode");

-- CreateIndex
CREATE INDEX "WorkerAcclimatizationRecord_organizationId_workerId_effecti_idx" ON "WorkerAcclimatizationRecord"("organizationId", "workerId", "effectiveFrom");

-- CreateIndex
CREATE INDEX "WorkerAcclimatizationRecord_organizationId_phase_effectiveF_idx" ON "WorkerAcclimatizationRecord"("organizationId", "phase", "effectiveFrom");

-- CreateIndex
CREATE UNIQUE INDEX "WorkerAcclimatizationRecord_organizationId_id_key" ON "WorkerAcclimatizationRecord"("organizationId", "id");

-- CreateIndex
CREATE INDEX "Task_organizationId_intensity_isActive_idx" ON "Task"("organizationId", "intensity", "isActive");

-- CreateIndex
CREATE UNIQUE INDEX "Task_organizationId_id_key" ON "Task"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "Task_organizationId_code_key" ON "Task"("organizationId", "code");

-- CreateIndex
CREATE INDEX "EnvironmentalMeasurement_organizationId_facilityId_observed_idx" ON "EnvironmentalMeasurement"("organizationId", "facilityId", "observedAt");

-- CreateIndex
CREATE INDEX "EnvironmentalMeasurement_organizationId_zoneId_observedAt_idx" ON "EnvironmentalMeasurement"("organizationId", "zoneId", "observedAt");

-- CreateIndex
CREATE INDEX "EnvironmentalMeasurement_organizationId_metric_observedAt_idx" ON "EnvironmentalMeasurement"("organizationId", "metric", "observedAt");

-- CreateIndex
CREATE INDEX "EnvironmentalMeasurement_organizationId_classification_obse_idx" ON "EnvironmentalMeasurement"("organizationId", "classification", "observedAt");

-- CreateIndex
CREATE INDEX "EnvironmentalMeasurement_organizationId_sourceType_observed_idx" ON "EnvironmentalMeasurement"("organizationId", "sourceType", "observedAt");

-- CreateIndex
CREATE UNIQUE INDEX "EnvironmentalMeasurement_organizationId_id_key" ON "EnvironmentalMeasurement"("organizationId", "id");

-- CreateIndex
CREATE INDEX "HeatRiskAssessment_organizationId_zoneId_assessedAt_idx" ON "HeatRiskAssessment"("organizationId", "zoneId", "assessedAt");

-- CreateIndex
CREATE INDEX "HeatRiskAssessment_organizationId_riskLevel_assessedAt_idx" ON "HeatRiskAssessment"("organizationId", "riskLevel", "assessedAt");

-- CreateIndex
CREATE UNIQUE INDEX "HeatRiskAssessment_organizationId_id_key" ON "HeatRiskAssessment"("organizationId", "id");

-- CreateIndex
CREATE INDEX "Shift_organizationId_facilityId_startsAt_idx" ON "Shift"("organizationId", "facilityId", "startsAt");

-- CreateIndex
CREATE INDEX "Shift_organizationId_status_startsAt_idx" ON "Shift"("organizationId", "status", "startsAt");

-- CreateIndex
CREATE UNIQUE INDEX "Shift_organizationId_id_key" ON "Shift"("organizationId", "id");

-- CreateIndex
CREATE INDEX "ScheduleProposal_organizationId_status_createdAt_idx" ON "ScheduleProposal"("organizationId", "status", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "ScheduleProposal_organizationId_id_key" ON "ScheduleProposal"("organizationId", "id");

-- CreateIndex
CREATE UNIQUE INDEX "ScheduleProposal_organizationId_id_shiftId_key" ON "ScheduleProposal"("organizationId", "id", "shiftId");

-- CreateIndex
CREATE UNIQUE INDEX "ScheduleProposal_organizationId_shiftId_revision_key" ON "ScheduleProposal"("organizationId", "shiftId", "revision");

-- CreateIndex
CREATE INDEX "ScheduleAssignment_organizationId_proposalId_idx" ON "ScheduleAssignment"("organizationId", "proposalId");

-- CreateIndex
CREATE INDEX "ScheduleAssignment_organizationId_workerId_startsAt_idx" ON "ScheduleAssignment"("organizationId", "workerId", "startsAt");

-- CreateIndex
CREATE INDEX "ScheduleAssignment_organizationId_zoneId_startsAt_idx" ON "ScheduleAssignment"("organizationId", "zoneId", "startsAt");

-- CreateIndex
CREATE INDEX "ScheduleAssignment_organizationId_taskId_startsAt_idx" ON "ScheduleAssignment"("organizationId", "taskId", "startsAt");

-- CreateIndex
CREATE UNIQUE INDEX "ScheduleAssignment_organizationId_id_key" ON "ScheduleAssignment"("organizationId", "id");

-- CreateIndex
CREATE INDEX "SafetyAction_organizationId_status_dueAt_idx" ON "SafetyAction"("organizationId", "status", "dueAt");

-- CreateIndex
CREATE INDEX "SafetyAction_organizationId_workerId_status_idx" ON "SafetyAction"("organizationId", "workerId", "status");

-- CreateIndex
CREATE INDEX "SafetyAction_organizationId_shiftId_idx" ON "SafetyAction"("organizationId", "shiftId");

-- CreateIndex
CREATE UNIQUE INDEX "SafetyAction_organizationId_id_key" ON "SafetyAction"("organizationId", "id");

-- CreateIndex
CREATE INDEX "WorkerCheckIn_organizationId_workerId_checkedInAt_idx" ON "WorkerCheckIn"("organizationId", "workerId", "checkedInAt");

-- CreateIndex
CREATE INDEX "WorkerCheckIn_organizationId_status_checkedInAt_idx" ON "WorkerCheckIn"("organizationId", "status", "checkedInAt");

-- CreateIndex
CREATE INDEX "WorkerCheckIn_organizationId_shiftId_checkedInAt_idx" ON "WorkerCheckIn"("organizationId", "shiftId", "checkedInAt");

-- CreateIndex
CREATE UNIQUE INDEX "WorkerCheckIn_organizationId_id_key" ON "WorkerCheckIn"("organizationId", "id");

-- CreateIndex
CREATE INDEX "Incident_organizationId_facilityId_occurredAt_idx" ON "Incident"("organizationId", "facilityId", "occurredAt");

-- CreateIndex
CREATE INDEX "Incident_organizationId_status_severity_reportedAt_idx" ON "Incident"("organizationId", "status", "severity", "reportedAt");

-- CreateIndex
CREATE INDEX "Incident_organizationId_workerId_occurredAt_idx" ON "Incident"("organizationId", "workerId", "occurredAt");

-- CreateIndex
CREATE UNIQUE INDEX "Incident_organizationId_id_key" ON "Incident"("organizationId", "id");

-- CreateIndex
CREATE INDEX "AuditLog_organizationId_occurredAt_idx" ON "AuditLog"("organizationId", "occurredAt");

-- CreateIndex
CREATE INDEX "AuditLog_organizationId_entityType_entityId_occurredAt_idx" ON "AuditLog"("organizationId", "entityType", "entityId", "occurredAt");

-- CreateIndex
CREATE INDEX "AuditLog_organizationId_actorMembershipId_occurredAt_idx" ON "AuditLog"("organizationId", "actorMembershipId", "occurredAt");

-- CreateIndex
CREATE UNIQUE INDEX "AuditLog_organizationId_id_key" ON "AuditLog"("organizationId", "id");

-- AddForeignKey
ALTER TABLE "OrganizationMembership" ADD CONSTRAINT "OrganizationMembership_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OrganizationMembership" ADD CONSTRAINT "OrganizationMembership_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "OrganizationMembership" ADD CONSTRAINT "OrganizationMembership_organizationId_roleId_fkey" FOREIGN KEY ("organizationId", "roleId") REFERENCES "Role"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Role" ADD CONSTRAINT "Role_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RolePermission" ADD CONSTRAINT "RolePermission_organizationId_roleId_fkey" FOREIGN KEY ("organizationId", "roleId") REFERENCES "Role"("organizationId", "id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RolePermission" ADD CONSTRAINT "RolePermission_permissionId_fkey" FOREIGN KEY ("permissionId") REFERENCES "Permission"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Facility" ADD CONSTRAINT "Facility_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkZone" ADD CONSTRAINT "WorkZone_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkZone" ADD CONSTRAINT "WorkZone_organizationId_facilityId_fkey" FOREIGN KEY ("organizationId", "facilityId") REFERENCES "Facility"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Worker" ADD CONSTRAINT "Worker_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Worker" ADD CONSTRAINT "Worker_organizationId_facilityId_fkey" FOREIGN KEY ("organizationId", "facilityId") REFERENCES "Facility"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Worker" ADD CONSTRAINT "Worker_organizationId_homeZoneId_fkey" FOREIGN KEY ("organizationId", "homeZoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerAcclimatizationRecord" ADD CONSTRAINT "WorkerAcclimatizationRecord_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerAcclimatizationRecord" ADD CONSTRAINT "WorkerAcclimatizationRecord_organizationId_workerId_fkey" FOREIGN KEY ("organizationId", "workerId") REFERENCES "Worker"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerAcclimatizationRecord" ADD CONSTRAINT "WorkerAcclimatizationRecord_organizationId_recordedByMembe_fkey" FOREIGN KEY ("organizationId", "recordedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Task" ADD CONSTRAINT "Task_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Task" ADD CONSTRAINT "Task_organizationId_defaultZoneId_fkey" FOREIGN KEY ("organizationId", "defaultZoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EnvironmentalMeasurement" ADD CONSTRAINT "EnvironmentalMeasurement_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EnvironmentalMeasurement" ADD CONSTRAINT "EnvironmentalMeasurement_organizationId_facilityId_fkey" FOREIGN KEY ("organizationId", "facilityId") REFERENCES "Facility"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EnvironmentalMeasurement" ADD CONSTRAINT "EnvironmentalMeasurement_organizationId_zoneId_facilityId_fkey" FOREIGN KEY ("organizationId", "zoneId", "facilityId") REFERENCES "WorkZone"("organizationId", "id", "facilityId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EnvironmentalMeasurement" ADD CONSTRAINT "EnvironmentalMeasurement_organizationId_recordedByMembersh_fkey" FOREIGN KEY ("organizationId", "recordedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeatRiskAssessment" ADD CONSTRAINT "HeatRiskAssessment_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeatRiskAssessment" ADD CONSTRAINT "HeatRiskAssessment_organizationId_zoneId_fkey" FOREIGN KEY ("organizationId", "zoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeatRiskAssessment" ADD CONSTRAINT "HeatRiskAssessment_organizationId_wbgtMeasurementId_fkey" FOREIGN KEY ("organizationId", "wbgtMeasurementId") REFERENCES "EnvironmentalMeasurement"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "HeatRiskAssessment" ADD CONSTRAINT "HeatRiskAssessment_organizationId_createdByMembershipId_fkey" FOREIGN KEY ("organizationId", "createdByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Shift" ADD CONSTRAINT "Shift_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Shift" ADD CONSTRAINT "Shift_organizationId_facilityId_fkey" FOREIGN KEY ("organizationId", "facilityId") REFERENCES "Facility"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Shift" ADD CONSTRAINT "Shift_organizationId_createdByMembershipId_fkey" FOREIGN KEY ("organizationId", "createdByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleProposal" ADD CONSTRAINT "ScheduleProposal_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleProposal" ADD CONSTRAINT "ScheduleProposal_organizationId_shiftId_fkey" FOREIGN KEY ("organizationId", "shiftId") REFERENCES "Shift"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleProposal" ADD CONSTRAINT "ScheduleProposal_organizationId_proposedByMembershipId_fkey" FOREIGN KEY ("organizationId", "proposedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleProposal" ADD CONSTRAINT "ScheduleProposal_organizationId_reviewedByMembershipId_fkey" FOREIGN KEY ("organizationId", "reviewedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleProposal" ADD CONSTRAINT "ScheduleProposal_organizationId_approvedByMembershipId_fkey" FOREIGN KEY ("organizationId", "approvedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleAssignment" ADD CONSTRAINT "ScheduleAssignment_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleAssignment" ADD CONSTRAINT "ScheduleAssignment_organizationId_proposalId_shiftId_fkey" FOREIGN KEY ("organizationId", "proposalId", "shiftId") REFERENCES "ScheduleProposal"("organizationId", "id", "shiftId") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleAssignment" ADD CONSTRAINT "ScheduleAssignment_organizationId_workerId_fkey" FOREIGN KEY ("organizationId", "workerId") REFERENCES "Worker"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleAssignment" ADD CONSTRAINT "ScheduleAssignment_organizationId_taskId_fkey" FOREIGN KEY ("organizationId", "taskId") REFERENCES "Task"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "ScheduleAssignment" ADD CONSTRAINT "ScheduleAssignment_organizationId_zoneId_fkey" FOREIGN KEY ("organizationId", "zoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_shiftId_fkey" FOREIGN KEY ("organizationId", "shiftId") REFERENCES "Shift"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_assignmentId_fkey" FOREIGN KEY ("organizationId", "assignmentId") REFERENCES "ScheduleAssignment"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_workerId_fkey" FOREIGN KEY ("organizationId", "workerId") REFERENCES "Worker"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_zoneId_fkey" FOREIGN KEY ("organizationId", "zoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "SafetyAction" ADD CONSTRAINT "SafetyAction_organizationId_verifiedByMembershipId_fkey" FOREIGN KEY ("organizationId", "verifiedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerCheckIn" ADD CONSTRAINT "WorkerCheckIn_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerCheckIn" ADD CONSTRAINT "WorkerCheckIn_organizationId_workerId_fkey" FOREIGN KEY ("organizationId", "workerId") REFERENCES "Worker"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerCheckIn" ADD CONSTRAINT "WorkerCheckIn_organizationId_shiftId_fkey" FOREIGN KEY ("organizationId", "shiftId") REFERENCES "Shift"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkerCheckIn" ADD CONSTRAINT "WorkerCheckIn_organizationId_zoneId_fkey" FOREIGN KEY ("organizationId", "zoneId") REFERENCES "WorkZone"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_facilityId_fkey" FOREIGN KEY ("organizationId", "facilityId") REFERENCES "Facility"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_zoneId_facilityId_fkey" FOREIGN KEY ("organizationId", "zoneId", "facilityId") REFERENCES "WorkZone"("organizationId", "id", "facilityId") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_workerId_fkey" FOREIGN KEY ("organizationId", "workerId") REFERENCES "Worker"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_shiftId_fkey" FOREIGN KEY ("organizationId", "shiftId") REFERENCES "Shift"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Incident" ADD CONSTRAINT "Incident_organizationId_reportedByMembershipId_fkey" FOREIGN KEY ("organizationId", "reportedByMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_organizationId_actorMembershipId_fkey" FOREIGN KEY ("organizationId", "actorMembershipId") REFERENCES "OrganizationMembership"("organizationId", "id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Domain invariants that Prisma's schema language cannot currently express.
ALTER TABLE "WorkerAcclimatizationRecord"
  ADD CONSTRAINT "WorkerAcclimatizationRecord_effective_dates_check"
  CHECK ("effectiveTo" IS NULL OR "effectiveTo" >= "effectiveFrom");

ALTER TABLE "Task"
  ADD CONSTRAINT "Task_minimum_crew_positive_check"
  CHECK ("minimumCrew" > 0);

ALTER TABLE "EnvironmentalMeasurement"
  ADD CONSTRAINT "EnvironmentalMeasurement_unit_matches_metric_check"
  CHECK (
    ("metric" IN ('WBGT', 'AIR_TEMPERATURE', 'NATURAL_WET_BULB_TEMPERATURE', 'GLOBE_TEMPERATURE') AND "unit" = 'CELSIUS') OR
    ("metric" = 'RELATIVE_HUMIDITY' AND "unit" = 'PERCENT') OR
    ("metric" = 'WIND_SPEED' AND "unit" = 'METERS_PER_SECOND') OR
    ("metric" = 'SOLAR_RADIATION' AND "unit" = 'WATTS_PER_SQUARE_METER')
  );

ALTER TABLE "HeatRiskAssessment"
  ADD CONSTRAINT "HeatRiskAssessment_wbgt_provenance_fields_check"
  CHECK (
    ("wbgtProvenance" = 'UNAVAILABLE' AND "wbgtMeasurementId" IS NULL AND "wbgtValueCelsius" IS NULL) OR
    ("wbgtProvenance" IN ('MEASURED', 'ESTIMATED') AND "wbgtMeasurementId" IS NOT NULL AND "wbgtValueCelsius" IS NOT NULL)
  );

CREATE FUNCTION validate_assessment_wbgt_provenance() RETURNS trigger AS $$
DECLARE
  measurement_metric "EnvironmentalMetric";
  measurement_unit "EnvironmentalUnit";
  measurement_classification "MeasurementClassification";
  measurement_value DECIMAL(12, 4);
BEGIN
  IF NEW."wbgtProvenance" = 'UNAVAILABLE' THEN
    RETURN NEW;
  END IF;

  SELECT "metric", "unit", "classification", "value"
    INTO measurement_metric, measurement_unit, measurement_classification, measurement_value
    FROM "EnvironmentalMeasurement"
    WHERE "organizationId" = NEW."organizationId"
      AND "id" = NEW."wbgtMeasurementId";

  IF NOT FOUND
    OR measurement_metric <> 'WBGT'
    OR measurement_unit <> 'CELSIUS'
    OR measurement_classification::text <> NEW."wbgtProvenance"::text
    OR measurement_value <> NEW."wbgtValueCelsius" THEN
    RAISE EXCEPTION 'Assessment WBGT provenance must match its referenced WBGT measurement';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER "HeatRiskAssessment_validate_wbgt_provenance"
  BEFORE INSERT OR UPDATE OF "organizationId", "wbgtMeasurementId", "wbgtProvenance", "wbgtValueCelsius"
  ON "HeatRiskAssessment"
  FOR EACH ROW EXECUTE FUNCTION validate_assessment_wbgt_provenance();

CREATE FUNCTION protect_referenced_wbgt_measurement() RETURNS trigger AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM "HeatRiskAssessment"
    WHERE "organizationId" = OLD."organizationId"
      AND "wbgtMeasurementId" = OLD."id"
  ) AND (
    NEW."metric" IS DISTINCT FROM OLD."metric" OR
    NEW."unit" IS DISTINCT FROM OLD."unit" OR
    NEW."classification" IS DISTINCT FROM OLD."classification" OR
    NEW."value" IS DISTINCT FROM OLD."value"
  ) THEN
    RAISE EXCEPTION 'Referenced WBGT measurement provenance is immutable; record a correction as a new measurement';
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER "EnvironmentalMeasurement_protect_assessment_provenance"
  BEFORE UPDATE OF "metric", "unit", "classification", "value"
  ON "EnvironmentalMeasurement"
  FOR EACH ROW EXECUTE FUNCTION protect_referenced_wbgt_measurement();

ALTER TABLE "Shift"
  ADD CONSTRAINT "Shift_time_range_check"
  CHECK ("endsAt" > "startsAt");

ALTER TABLE "ScheduleProposal"
  ADD CONSTRAINT "ScheduleProposal_approval_before_publish_check"
  CHECK (
    "status" <> 'PUBLISHED' OR
    ("approvedByMembershipId" IS NOT NULL AND "approvedAt" IS NOT NULL AND "publishedAt" IS NOT NULL)
  );

ALTER TABLE "ScheduleAssignment"
  ADD CONSTRAINT "ScheduleAssignment_time_range_check"
  CHECK ("endsAt" > "startsAt");

ALTER TABLE "Incident"
  ADD CONSTRAINT "Incident_closed_state_check"
  CHECK ("status" <> 'CLOSED' OR "closedAt" IS NOT NULL);
