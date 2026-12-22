/**
 * 业务常量：偏好存储、日志上限、规则递归深度等
 */
export class AppConstants {
  static readonly PREF_NAME: string = 'smart_home_store';
  static readonly PREF_KEY_STATE: string = 'home_state_v1';
  static readonly STATE_VERSION: number = 1;

  static readonly APP_NAME: string = '智居中枢';
  static readonly APP_SUBTITLE: string = 'HarmonyOS 智能家居总控系统';

  static readonly REVISION_KEY: string = 'revision';
  static readonly MAX_LOG: number = 200;
  static readonly MAX_RULE_DEPTH: number = 3;
  static readonly PERSIST_DELAY: number = 400;
  static readonly SIM_INTERVAL: number = 3000;

  static readonly AUTHOR: string = '马兴翔';
  static readonly STUDENT_ID: string = '20230105207';
  static readonly CLASS_NAME: string = '24物联1班';
  static readonly COURSE: string = '移动应用开发基础';
  static readonly TEACHER: string = '王旗';
  static readonly VERSION: string = '1.0.0';
}
