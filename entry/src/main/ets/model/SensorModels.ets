/**
 * 环境传感器状态（Mock 数据源，支持手动调节与自动仿真）
 */
export interface SensorDto {
  temperature: number;
  humidity: number;
  lux: number;
  pm25: number;
  presence: boolean;
  updatedAt: number;
}

export class SensorState {
  temperature: number = 26.0;
  humidity: number = 52.0;
  lux: number = 260;
  pm25: number = 38;
  presence: boolean = true;
  updatedAt: number = 0;

  get comfortText(): string {
    if (this.temperature >= 28) {
      return '偏热';
    }
    if (this.temperature <= 18) {
      return '偏冷';
    }
    if (this.humidity < 35) {
      return '干燥';
    }
    if (this.humidity > 70) {
      return '潮湿';
    }
    return '舒适';
  }

  get comfortColor(): string {
    if (this.comfortText === '舒适') {
      return '#35E0B2';
    }
    if (this.comfortText === '干燥' || this.comfortText === '潮湿') {
      return '#6C9BFF';
    }
    return '#FFC168';
  }

  get airText(): string {
    if (this.pm25 <= 35) {
      return '优';
    }
    if (this.pm25 <= 75) {
      return '良';
    }
    if (this.pm25 <= 115) {
      return '轻度污染';
    }
    return '中度污染';
  }

  get lightText(): string {
    if (this.lux < 30) {
      return '昏暗';
    }
    if (this.lux < 300) {
      return '柔和';
    }
    if (this.lux < 1000) {
      return '明亮';
    }
    return '强光';
  }

  get presenceText(): string {
    return this.presence ? '有人在家' : '无人在家';
  }

  toDto(): SensorDto {
    const dto: SensorDto = {
      temperature: this.temperature,
      humidity: this.humidity,
      lux: this.lux,
      pm25: this.pm25,
      presence: this.presence,
      updatedAt: this.updatedAt
    };
    return dto;
  }

  static fromDto(dto: SensorDto): SensorState {
    const state = new SensorState();
    state.temperature = dto.temperature;
    state.humidity = dto.humidity;
    state.lux = dto.lux;
    state.pm25 = dto.pm25;
    state.presence = dto.presence;
    state.updatedAt = dto.updatedAt;
    return state;
  }
}
