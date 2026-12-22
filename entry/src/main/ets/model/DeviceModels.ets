import { RoomInfo, Rooms } from './RoomModels';
import { AppTheme } from '../common/AppTheme';

/**
 * 设备类型
 */
export enum DeviceType {
  LIGHT = 'LIGHT',
  AC = 'AC',
  CURTAIN = 'CURTAIN',
  SOCKET = 'SOCKET',
  SENSOR = 'SENSOR',
  LOCK = 'LOCK',
  HUMIDIFIER = 'HUMIDIFIER',
  PURIFIER = 'PURIFIER',
  FAN = 'FAN'
}

/**
 * 设备的可序列化数据传输对象（用于持久化）
 */
export interface DeviceDto {
  id: string;
  name: string;
  type: string;
  roomId: string;
  power: boolean;
  online: boolean;
  brightness: number;
  colorTemp: number;
  targetTemp: number;
  openPercent: number;
  fanLevel: number;
  todayKwh: number;
  totalMinutes: number;
  updatedAt: number;
}

/**
 * 设备实体：封装状态与状态描述逻辑（面向对象）
 */
export class Device {
  id: string;
  name: string;
  type: DeviceType;
  roomId: string;
  power: boolean = false;
  online: boolean = true;
  brightness: number = 60;
  colorTemp: number = 4000;
  targetTemp: number = 26;
  openPercent: number = 50;
  fanLevel: number = 1;
  todayKwh: number = 0;
  totalMinutes: number = 0;
  updatedAt: number = 0;

  constructor(id: string, name: string, type: DeviceType, roomId: string) {
    this.id = id;
    this.name = name;
    this.type = type;
    this.roomId = roomId;
  }

  get controllable(): boolean {
    return this.type !== DeviceType.SENSOR;
  }

  get roomName(): string {
    return Rooms.nameOf(this.roomId);
  }

  get typeLabel(): string {
    switch (this.type) {
      case DeviceType.LIGHT:
        return '照明';
      case DeviceType.AC:
        return '空调';
      case DeviceType.CURTAIN:
        return '窗帘';
      case DeviceType.SOCKET:
        return '插座';
      case DeviceType.SENSOR:
        return '传感器';
      case DeviceType.LOCK:
        return '门锁';
      case DeviceType.HUMIDIFIER:
        return '加湿器';
      case DeviceType.PURIFIER:
        return '净化器';
      case DeviceType.FAN:
        return '风扇';
      default:
        return '设备';
    }
  }

  get iconText(): string {
    switch (this.type) {
      case DeviceType.LIGHT:
        return '💡';
      case DeviceType.AC:
        return '❄';
      case DeviceType.CURTAIN:
        return '🪟';
      case DeviceType.SOCKET:
        return '🔌';
      case DeviceType.SENSOR:
        return '📡';
      case DeviceType.LOCK:
        return '🔐';
      case DeviceType.HUMIDIFIER:
        return '💧';
      case DeviceType.PURIFIER:
        return '🌬';
      case DeviceType.FAN:
        return '🍃';
      default:
        return '🔘';
    }
  }

  get accentColor(): string {
    switch (this.type) {
      case DeviceType.LIGHT:
        return AppTheme.AMBER;
      case DeviceType.AC:
        return AppTheme.BLUE;
      case DeviceType.CURTAIN:
        return AppTheme.PURPLE;
      case DeviceType.SOCKET:
        return AppTheme.PINK;
      case DeviceType.SENSOR:
        return AppTheme.ACCENT;
      case DeviceType.LOCK:
        return AppTheme.RED;
      case DeviceType.HUMIDIFIER:
        return '#5ED6FF';
      case DeviceType.PURIFIER:
        return AppTheme.ACCENT;
      case DeviceType.FAN:
        return '#9BE8C8';
      default:
        return AppTheme.TEXT_SUB;
    }
  }

  hasBrightness(): boolean {
    return this.type === DeviceType.LIGHT;
  }

  hasColorTemp(): boolean {
    return this.type === DeviceType.LIGHT;
  }

  hasTargetTemp(): boolean {
    return this.type === DeviceType.AC;
  }

  hasOpenPercent(): boolean {
    return this.type === DeviceType.CURTAIN;
  }

  hasFanLevel(): boolean {
    return this.type === DeviceType.AC || this.type === DeviceType.FAN || this.type === DeviceType.PURIFIER;
  }

  get stateText(): string {
    if (!this.online) {
      return '设备离线';
    }
    if (this.type === DeviceType.SENSOR) {
      return '实时采集中';
    }
    if (!this.power) {
      return this.type === DeviceType.CURTAIN ? '已关闭' : '已关闭';
    }
    if (this.type === DeviceType.LIGHT) {
      return '已开启 · 亮度 ' + this.brightness.toString() + '%';
    }
    if (this.type === DeviceType.AC) {
      return '运行中 · ' + this.targetTemp.toString() + '℃';
    }
    if (this.type === DeviceType.CURTAIN) {
      return '已打开 ' + this.openPercent.toString() + '%';
    }
    if (this.type === DeviceType.LOCK) {
      return '已上锁';
    }
    if (this.type === DeviceType.HUMIDIFIER) {
      return '加湿中';
    }
    return '已开启';
  }

  get fanLevelText(): string {
    if (this.fanLevel === 1) {
      return '低风';
    }
    if (this.fanLevel === 2) {
      return '中风';
    }
    return '高风';
  }

  toggle(): boolean {
    this.power = !this.power;
    this.updatedAt = Date.now();
    return this.power;
  }

  setPower(on: boolean): void {
    this.power = on;
    this.updatedAt = Date.now();
  }

  toDto(): DeviceDto {
    const dto: DeviceDto = {
      id: this.id,
      name: this.name,
      type: this.type.toString(),
      roomId: this.roomId,
      power: this.power,
      online: this.online,
      brightness: this.brightness,
      colorTemp: this.colorTemp,
      targetTemp: this.targetTemp,
      openPercent: this.openPercent,
      fanLevel: this.fanLevel,
      todayKwh: this.todayKwh,
      totalMinutes: this.totalMinutes,
      updatedAt: this.updatedAt
    };
    return dto;
  }

  static fromDto(dto: DeviceDto): Device {
    const device = new Device(dto.id, dto.name, dto.type as DeviceType, dto.roomId);
    device.power = dto.power;
    device.online = dto.online;
    device.brightness = dto.brightness;
    device.colorTemp = dto.colorTemp;
    device.targetTemp = dto.targetTemp;
    device.openPercent = dto.openPercent;
    device.fanLevel = dto.fanLevel;
    device.todayKwh = dto.todayKwh;
    device.totalMinutes = dto.totalMinutes;
    device.updatedAt = dto.updatedAt;
    return device;
  }

  toJson(): string {
    return JSON.stringify(this.toDto());
  }

  static fromJson(json: string): Device {
    const dto = JSON.parse(json) as DeviceDto;
    return Device.fromDto(dto);
  }
}
