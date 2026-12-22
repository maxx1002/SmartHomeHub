import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { HomeRepository } from '../service/HomeRepository';
import { SimulatorService } from '../service/SimulatorService';

const DOMAIN: number = 0x0000;
const TAG: string = 'SmartHomeHub';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    SimulatorService.instance.stop();
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageCreate');
    this.applyWindowStyle(windowStage);

    HomeRepository.instance.init(this.context).then(() => {
      if (HomeRepository.instance.settings.autoSimulate) {
        SimulatorService.instance.start(HomeRepository.instance);
      }
      hilog.info(DOMAIN, TAG, 'data ready, devices=%{public}d', HomeRepository.instance.devices.length);
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
          return;
        }
        hilog.info(DOMAIN, TAG, '%{public}s', 'Succeeded in loading the content.');
      });
    }).catch((error: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'Init failed: %{public}s', JSON.stringify(error));
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, TAG, 'Fallback load failed: %{public}s', JSON.stringify(err));
        }
      });
    });
  }

  private applyWindowStyle(windowStage: window.WindowStage): void {
    windowStage.getMainWindow().then((win: window.Window) => {
      win.setWindowSystemBarProperties({
        statusBarColor: '#0A1120',
        statusBarContentColor: '#FFFFFF',
        navigationBarColor: '#0A1120',
        navigationBarContentColor: '#FFFFFF'
      });
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'Ability onBackground');
  }
}
