import { Injectable, Inject } from '@nestjs/common';
import { IRefreshTokenRepository } from '../../interfaces/repositories/refresh-token-repository.interface';
import { LoginHistoryDto } from '../../dtos/auth/login-history.dto';

@Injectable()
export class GetLoginHistoryUseCase {
  constructor(
    @Inject('IRefreshTokenRepository')
    private readonly refreshTokenRepository: IRefreshTokenRepository,
  ) {}

  async execute(userId: string, currentJti: string): Promise<LoginHistoryDto[]> {
    // Get all refresh tokens for the user (valid and revoked)
    const tokens = await this.refreshTokenRepository.findByUserId(userId);

    // Map to LoginHistoryDto and sort by createdAt DESC
    const loginHistory: LoginHistoryDto[] = tokens
      .map((token) => ({
        id: token.id,
        loginDate: token.createdAt,
        deviceInfo: token.deviceInfo,
        userAgent: token.userAgent,
        isCurrentSession: token.jti === currentJti,
      }))
      .sort((a, b) => b.loginDate.getTime() - a.loginDate.getTime());

    return loginHistory;
  }
}