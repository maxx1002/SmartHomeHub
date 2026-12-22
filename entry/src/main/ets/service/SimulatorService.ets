import { HomeRepository } from './HomeRepository';
import { AppConstants } from '../common/AppConstants';

/**
 * 环境仿真服务：定时推动温度/湿度/光照/PM2.5/人体存在变化，
 * 并把新的环境快照写入仓库，从而驱动规则引擎自动联动。
 */
export class SimulatorService {
  private static sInstance: SimulatorService | null = null;

  static get instance(): SimulatorService {
    let inst = SimulatorService.sInstance;
    if (inst === null) {
      inst = new SimulatorService();
      SimulatorService.sInstance = inst;
    }
    return inst;
  }

  private timer: number = -1;
  private tickCount: number = 0;

  get running(): boolean {
    return this.timer !== -1;
  }

  get ticks(): number {
    return this.tickCount;
  }

  start(repo: HomeRepository): void {
    if (this.timer !== -1) {
      return;
    }
    this.timer = setInterval(() => {
      this.tick(repo);
    }, AppConstants.SIM_INTERVAL);
  }

  stop(): void {
    if (this.timer !== -1) {
      clearInterval(this.timer);
      this.timer = -1;
    }
  }

  /**
   * 一次环境演化：随机游走 + 空调温度收敛 + 昼夜光照
   */
  tick(repo: HomeRepository): void {
    this.tickCount = this.tickCount + 1;
    const speed = Math.max(1, repo.settings.speed);
    const sensor = repo.sensor;

    let temperature = sensor.temperature + (Math.random() - 0.5) * 0.8 * speed;
    const ac = repo.findDevice('dev_ac_living');
    if (ac !== undefined && ac.power) {
      temperature = temperature + (ac.targetTemp - temperature) * 0.1;
    }
    temperature = Math.min(38, Math.max(12, temperature));

    let humidity = sensor.humidity + (Math.random() - 0.5) * 2.4 * speed;
    const humidifier = repo.findDevice('dev_humidifier_bedroom');
    if (humidifier !== undefined && humidifier.power) {
      humidity = humidity + 1.2;
    }
    humidity = Math.min(88, Math.max(22, humidity));

    const hour = new Date().getHours();
    let lux = 0;
    if (hour >= 6 && hour <= 18) {
      lux = 360 + Math.random() * 280;
    } else {
      lux = 10 + Math.random() * 24;
    }

    let pm25 = sensor.pm25 + (Math.random() - 0.5) * 9 * speed;
    const purifier = repo.findDevice('dev_purifier_study');
    if (purifier !== undefined && purifier.power) {
      pm25 = pm25 - 2.5;
    }
    pm25 = Math.min(200, Math.max(8, pm25));

    let presence = sensor.presence;
    if (Math.random() < 0.03) {
      presence = !presence;
    }

    repo.applySensorValues(temperature, humidity, lux, pm25, presence);
  }

  /**
   * 模拟突发高温，用于演示规则联动
   */
  heatWave(repo: HomeRepository): void {
    const sensor = repo.sensor;
    repo.applySensorValues(31.5, sensor.humidity, sensor.lux, sensor.pm25, sensor.presence);
  }

  /**
   * 模拟空气变差
   */
  dustStorm(repo: HomeRepository): void {
    const sensor = repo.sensor;
    repo.applySensorValues(sensor.temperature, sensor.humidity, sensor.lux, 96, sensor.presence);
  }
}
