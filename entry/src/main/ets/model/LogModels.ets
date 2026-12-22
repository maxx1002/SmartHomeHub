/**
 * 事件日志实体
 */
export enum LogLevel {
  DEVICE = 'DEVICE',
  RULE = 'RULE',
  SCENE = 'SCENE',
  SYSTEM = 'SYSTEM'
}

export interface LogDto {
  id: string;
  time: number;
  level: string;
  source: string;
  message: string;
}

export class LogEntry {
  id: string;
  time: number;
  level: LogLevel;
  source: string;
  message: string;

  constructor(id: string, time: number, level: LogLevel, source: string, message: string) {
    this.id = id;
    this.time = time;
    this.level = level;
    this.source = source;
    this.message = message;
  }

  get levelLabel(): string {
    switch (this.level) {
      case LogLevel.DEVICE:
        return '设备';
      case LogLevel.RULE:
        return '规则';
      case LogLevel.SCENE:
        return '场景';
      default:
        return '系统';
    }
  }

  get levelColor(): string {
    switch (this.level) {
      case LogLevel.DEVICE:
        return '#6C9BFF';
      case LogLevel.RULE:
        return '#35E0B2';
      case LogLevel.SCENE:
        return '#B08CFF';
      default:
        return '#FFC168';
    }
  }

  toDto(): LogDto {
    const dto: LogDto = {
      id: this.id,
      time: this.time,
      level: this.level.toString(),
      source: this.source,
      message: this.message
    };
    return dto;
  }

  static fromDto(dto: LogDto): LogEntry {
    return new LogEntry(dto.id, dto.time, dto.level as LogLevel, dto.source, dto.message);
  }
}
