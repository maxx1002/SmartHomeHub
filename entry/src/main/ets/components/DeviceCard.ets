import { AppTheme } from '../common/AppTheme';
import { PowerSwitch } from './PowerSwitch';

/**
 * 设备卡片：图标徽章 + 名称 + 状态 + 开关
 * 开关与详情点击区域分离，避免事件冲突
 */
@Component
export struct DeviceCard {
  @Prop deviceId: string = '';
  @Prop name: string = '';
  @Prop icon: string = '💡';
  @Prop accent: string = AppTheme.ACCENT;
  @Prop roomLabel: string = '';
  @Prop stateLabel: string = '';
  @Prop powerOn: boolean = false;
  @Prop controllable: boolean = true;
  onToggle: (id: string) => void = () => {
  };
  onOpen: (id: string) => void = () => {
  };

  build() {
    Column({ space: 12 }) {
      Row() {
        Text(this.icon)
          .fontSize(19)
          .width(38)
          .height(38)
          .textAlign(TextAlign.Center)
          .borderRadius(12)
          .backgroundColor(this.powerOn ? this.accent + '26' : AppTheme.CARD_ALT)
        Blank()
        if (this.controllable) {
          PowerSwitch({
            checked: this.powerOn,
            accent: this.accent,
            onSwitch: () => {
              this.onToggle(this.deviceId);
            }
          })
        } else {
          Text('实时')
            .fontSize(10)
            .fontColor(AppTheme.ACCENT)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(8)
            .backgroundColor('#173A33')
        }
      }
      .width('100%')

      Column({ space: 3 }) {
        Text(this.name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(this.roomLabel + ' · ' + this.stateLabel)
          .fontSize(10)
          .fontColor(this.powerOn ? this.accent : AppTheme.TEXT_MUTE)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .onClick(() => {
        this.onOpen(this.deviceId);
      })
    }
    .width('100%')
    .padding(14)
    .borderRadius(AppTheme.RADIUS_CARD)
    .backgroundColor(AppTheme.CARD)
    .border({ width: 1, color: this.powerOn ? this.accent + '33' : AppTheme.BORDER })
  }
}
