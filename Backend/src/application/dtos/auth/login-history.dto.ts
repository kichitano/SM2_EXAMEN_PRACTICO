import { ApiProperty } from '@nestjs/swagger';

export class LoginHistoryDto {
  @ApiProperty({ description: 'Unique identifier of the login session' })
  id!: string;

  @ApiProperty({ description: 'Date and time of login' })
  loginDate!: Date;

  @ApiProperty({ description: 'Device information', nullable: true })
  deviceInfo!: string | null;

  @ApiProperty({ description: 'User agent string', nullable: true })
  userAgent!: string | null;

  @ApiProperty({ description: 'Whether this is the current session' })
  isCurrentSession!: boolean;
}

class LoginHistoryDataDto {
  @ApiProperty({ type: [LoginHistoryDto] })
  loginHistory!: LoginHistoryDto[];

  @ApiProperty({ description: 'Total number of login records' })
  total!: number;
}

export class LoginHistoryResponseDto {
  @ApiProperty({ description: 'Success status' })
  success!: boolean;

  @ApiProperty({ type: LoginHistoryDataDto })
  data!: LoginHistoryDataDto;
}
