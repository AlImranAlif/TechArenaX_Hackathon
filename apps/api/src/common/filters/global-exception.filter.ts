import {
  ArgumentsHost,
  Catch,
  ExceptionFilter,
  HttpException,
  HttpStatus,
  Logger,
} from "@nestjs/common";
import type { Request, Response } from "express";

@Catch()
export class GlobalExceptionFilter implements ExceptionFilter {
  private readonly logger = new Logger(GlobalExceptionFilter.name);

  catch(exception: unknown, host: ArgumentsHost): void {
    const http = host.switchToHttp();
    const request = http.getRequest<Request>();
    const response = http.getResponse<Response>();
    const statusCode =
      exception instanceof HttpException
        ? exception.getStatus()
        : HttpStatus.INTERNAL_SERVER_ERROR;

    if (
      statusCode >= HttpStatus.INTERNAL_SERVER_ERROR &&
      !(exception instanceof HttpException)
    ) {
      this.logger.error(
        `Unhandled request error: ${request.method} ${request.url}`,
        exception instanceof Error ? exception.stack : undefined,
      );
    } else if (statusCode >= HttpStatus.INTERNAL_SERVER_ERROR) {
      this.logger.warn(
        `Request unavailable: ${request.method} ${request.url} (${statusCode})`,
      );
    }

    const exceptionResponse =
      exception instanceof HttpException ? exception.getResponse() : undefined;
    const responseMessage =
      typeof exceptionResponse === "object" && exceptionResponse !== null
        ? (exceptionResponse as { message?: unknown }).message
        : exceptionResponse;
    const message =
      exception instanceof HttpException
        ? typeof responseMessage === "string" || Array.isArray(responseMessage)
          ? responseMessage
          : exception.message
        : "Internal server error";

    response.status(statusCode).json({
      statusCode,
      error: HttpStatus[statusCode] ?? "ERROR",
      message,
      path: request.url,
      timestamp: new Date().toISOString(),
    });
  }
}
