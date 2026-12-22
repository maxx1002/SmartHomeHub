/**
 * 时间与数字格式化工具
 */
export class DateUtil {
  static two(n: number): string {
    return n < 10 ? '0' + n.toString() : n.toString();
  }

  static timeOf(timestamp: number): string {
    const d = new Date(timestamp);
    return DateUtil.two(d.getHours()) + ':' + DateUtil.two(d.getMinutes());
  }

  static timeWithSecond(timestamp: number): string {
    const d = new Date(timestamp);
    return DateUtil.two(d.getHours()) + ':' + DateUtil.two(d.getMinutes()) + ':' + DateUtil.two(d.getSeconds());
  }

  static dateOf(timestamp: number): string {
    const d = new Date(timestamp);
    return DateUtil.two(d.getMonth() + 1) + '-' + DateUtil.two(d.getDate());
  }

  static dateTimeOf(timestamp: number): string {
    return DateUtil.dateOf(timestamp) + ' ' + DateUtil.timeOf(timestamp);
  }

  static minutesToLabel(minutes: number): string {
    const m = ((minutes % 1440) + 1440) % 1440;
    return DateUtil.two(Math.floor(m / 60)) + ':' + DateUtil.two(m % 60);
  }

  static relative(timestamp: number, now: number): string {
    const delta = Math.max(0, Math.floor((now - timestamp) / 1000));
    if (delta < 30) {
      return '刚刚';
    }
    if (delta < 3600) {
      return Math.floor(delta / 60).toString() + ' 分钟前';
    }
    if (delta < 86400) {
      return Math.floor(delta / 3600).toString() + ' 小时前';
    }
    return DateUtil.dateTimeOf(timestamp);
  }

  static weekday(): string {
    const names: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return names[new Date().getDay()];
  }

  static nowLabel(): string {
    return DateUtil.weekday() + ' ' + DateUtil.dateOf(Date.now());
  }

  static round1(v: number): string {
    const n = Math.round(v * 10) / 10;
    return n.toString();
  }

  static round2(v: number): string {
    const n = Math.round(v * 100) / 100;
    return n.toString();
  }
}
