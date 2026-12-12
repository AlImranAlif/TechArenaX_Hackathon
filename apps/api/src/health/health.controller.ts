import { Controller, Get, ServiceUnavailableException } from "@nestjs/common";
import { ApiOperation, ApiResponse, ApiTags } from "@nestjs/swagger";
import type { HealthResponse } from "@shadeshift/contracts";
import { PrismaService } from "../database/prisma.service.js";

@ApiTags("health")
@Controller()
export class HealthController {
  constructor(private readonly prisma: PrismaService) {}

  @Get("health")
  @ApiOperation({ summary: "Check API and PostgreSQL connectivity" })
  @ApiResponse({ status: 200, description: "API and database are available" })
  @ApiResponse({ status: 503, description: "Database is unavailable" })
  async check(): Promise<HealthResponse> {
    const connected = await this.prisma.checkConnection();

    if (!connected) {
      throw new ServiceUnavailableException("Database is unavailable");
    }

    return { status: "ok", database: "connected" };
  }
}
