/**
 * 唯一 ID 生成器（时间戳 + 自增序列，避免冲突）
 */
export class IdGen {
  private static seq: number = 0;

  static next(prefix: string): string {
    IdGen.seq = IdGen.seq + 1;
    const stamp = Date.now().toString(36);
    return prefix + '_' + stamp + '_' + IdGen.seq.toString();
  }
}
