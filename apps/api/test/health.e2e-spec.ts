import "reflect-metadata";
import { Test } from "@nestjs/testing";
import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import request from "supertest";
import type { INestApplication } from "@nestjs/common";
import { AppModule } from "../src/app.module.js";
import { GlobalExceptionFilter } from "../src/common/filters/global-exception.filter.js";
import { PrismaService } from "../src/database/prisma.service.js";

describe("health endpoint", () => {
  let app: INestApplication;
  const database = { checkConnection: vi.fn() };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PrismaService)
      .useValue(database)
      .compile();

    app = moduleRef.createNestApplication();
    app.setGlobalPrefix("api");
    app.useGlobalFilters(new GlobalExceptionFilter());
    await app.init();
  });

  afterAll(async () => {
    await app?.close();
  });

  it("reports the database as connected when the health query succeeds", async () => {
    database.checkConnection.mockResolvedValueOnce(true);

    const response = await request(app.getHttpServer())
      .get("/api/health")
      .expect(200);

    expect(response.body).toEqual({ status: "ok", database: "connected" });
  });

  it("returns service unavailable if the database cannot be checked", async () => {
    database.checkConnection.mockResolvedValueOnce(false);

    const response = await request(app.getHttpServer())
      .get("/api/health")
      .expect(503);

    expect(response.body).toMatchObject({
      statusCode: 503,
      message: "Database is unavailable",
    });
  });
});
