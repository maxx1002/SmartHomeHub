import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { AppConstants } from '../common/AppConstants';

/**
 * 持久化服务：基于 ArkData Preferences 保存整份应用状态 JSON
 * 应用重启后由 HomeRepository 反序列化恢复
 */
export class StorageService {
  private store: preferences.Preferences | null = null;

  async init(context: common.Context): Promise<void> {
    this.store = await preferences.getPreferences(context, AppConstants.PREF_NAME);
  }

  isReady(): boolean {
    return this.store !== null;
  }

  async read(): Promise<string> {
    if (this.store === null) {
      return '';
    }
    const value = await this.store.get(AppConstants.PREF_KEY_STATE, '');
    return value as string;
  }

  async write(content: string): Promise<void> {
    if (this.store === null) {
      return;
    }
    await this.store.put(AppConstants.PREF_KEY_STATE, content);
    await this.store.flush();
  }

  async clear(): Promise<void> {
    if (this.store === null) {
      return;
    }
    await this.store.clear();
    await this.store.flush();
  }
}
