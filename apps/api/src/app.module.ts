import { Module } from "@nestjs/common";
import { ConfigModule } from "@nestjs/config";
import { z } from "zod";
import { DatabaseModule } from "./database/database.module.js";
import { HealthModule } from "./health/health.module.js";

const environmentSchema = z.object({
  DATABASE_URL: z.string().url(),
  API_PORT: z.coerce.number().int().min(1).max(65535).default(4000),
});

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
      envFilePath: ["../../.env", ".env"],
      validate: (config: Record<string, unknown>) =>
        environmentSchema.parse(config),
    }),
    DatabaseModule,
    HealthModule,
  ],
})
export class AppModule {}
