/**
 * 应用全局设置
 */
export interface SettingsDto {
  familyName: string;
  autoSimulate: boolean;
  speed: number;
  notifyEnabled: boolean;
}

export class HomeSettings {
  familyName: string = '阳光小筑';
  autoSimulate: boolean = true;
  speed: number = 1;
  notifyEnabled: boolean = true;

  toDto(): SettingsDto {
    const dto: SettingsDto = {
      familyName: this.familyName,
      autoSimulate: this.autoSimulate,
      speed: this.speed,
      notifyEnabled: this.notifyEnabled
    };
    return dto;
  }

  static fromDto(dto: SettingsDto): HomeSettings {
    const settings = new HomeSettings();
    settings.familyName = dto.familyName;
    settings.autoSimulate = dto.autoSimulate;
    settings.speed = dto.speed;
    settings.notifyEnabled = dto.notifyEnabled;
    return settings;
  }
}
