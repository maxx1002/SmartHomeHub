import { promptAction, router } from '@kit.ArkUI';
import { AppTheme } from '../common/AppTheme';
import { AppHeader } from '../components/AppHeader';
import { EmptyState } from '../components/EmptyState';
import { Scene } from '../model/SceneModels';
import { RuleAction } from '../model/RuleModels';
import { HomeRepository } from '../service/HomeRepository';
import { RuleFormatter } from '../service/RuleFormatter';

const ACTION_ON: string = 'ON';
const ACTION_OFF: string = 'OFF';
const ACTION_BRIGHT: string = 'BRIGHT';
const ACTION_TEMP: string = 'TEMP';
const ACTION_CURTAIN: string = 'CURTAIN';

/**
 * 场景管理页：场景列表、动作编排与一键执行
 */
@Entry
@Component
struct ScenesPage {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State scenes: Scene[] = [];
  @State expandedId: string = '';
  @State showCreate: boolean = false;
  @State newName: string = '';
  @State addDeviceIndex: number = 0;
  @State addType: string = ACTION_ON;
  @State addValue: number = 50;

  private repo: HomeRepository = HomeRepository.instance;

  aboutToAppear(): void {
    this.sync();
  }

  onPageShow(): void {
    this.sync();
  }

  onDataChanged(): void {
    this.sync();
  }

  sync(): void {
    this.scenes = this.repo.scenes.map((item: Scene) => Scene.fromDto(item.toDto()));
  }

  private deviceOptions(): SelectOption[] {
    const list: SelectOption[] = [];
    for (let i = 0; i < this.repo.devices.length; i++) {
      const option: SelectOption = { value: this.repo.devices[i].name };
      list.push(option);
    }
    return list;
  }

  private currentDeviceName(): string {
    if (this.addDeviceIndex < 0 || this.addDeviceIndex >= this.repo.devices.length) {
      return '选择设备';
    }
    return this.repo.devices[this.addDeviceIndex].name;
  }

  private buildAction(): RuleAction {
    const devices = this.repo.devices;
    if (this.addDeviceIndex < 0 || this.addDeviceIndex >= devices.length) {
      return RuleAction.power('', false);
    }
    const device = devices[this.addDeviceIndex];
    if (this.addType === ACTION_OFF) {
      return RuleAction.power(device.id, false);
    }
    if (this.addType === ACTION_BRIGHT) {
      return RuleAction.brightness(device.id, this.addValue);
    }
    if (this.addType === ACTION_TEMP) {
      return RuleAction.temperature(device.id, this.addValue);
    }
    if (this.addType === ACTION_CURTAIN) {
      return RuleAction.curtain(device.id, this.addValue);
    }
    return RuleAction.power(device.id, true);
  }

  private actionSummary(scene: Scene): string {
    if (scene.actions.length === 0) {
      return '尚未编排动作';
    }
    const parts: string[] = [];
    for (let i = 0; i < scene.actions.length; i++) {
      parts.push(RuleFormatter.actionText(scene.actions[i], this.repo.devices, this.repo.scenes));
    }
    let text = '';
    for (let i = 0; i < parts.length; i++) {
      text = text + (i === 0 ? '' : '、') + parts[i];
    }
    return text;
  }

  private confirmDelete(scene: Scene): void {
    promptAction.showDialog({
      title: '删除场景',
      message: '确认删除「' + scene.name + '」吗？该操作不会影响已有设备状态。',
      buttons: [
        { text: '取消', color: AppTheme.TEXT_SUB },
        { text: '删除', color: AppTheme.RED }
      ]
    }).then((result) => {
      if (result.index === 1) {
        this.repo.deleteScene(scene.id);
        promptAction.showToast({ message: '场景已删除', duration: 1500 });
        this.sync();
      }
    });
  }

  @Builder
  actionTypeChip(type: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.addType === type ? AppTheme.BG : AppTheme.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .borderRadius(10)
      .backgroundColor(this.addType === type ? AppTheme.ACCENT : AppTheme.CARD_ALT)
      .margin({ right: 6, bottom: 6 })
      .onClick(() => {
        this.addType = type;
        if (type === ACTION_BRIGHT) {
          this.addValue = 50;
        } else if (type === ACTION_TEMP) {
          this.addValue = 26;
        } else if (type === ACTION_CURTAIN) {
          this.addValue = 60;
        }
      })
  }

  build() {
    Column() {
      AppHeader({
        title: '场景管理',
        subtitle: '共 ' + this.scenes.length.toString() + ' 个场景 · 点「执行」即可运行',
        showBack: true,
        badge: this.repo.activeSceneName,
        onBack: () => {
          router.back();
        }
      })

      Scroll() {
        Column({ space: 12 }) {
          // 新建场景
          if (this.showCreate) {
            Column({ space: 10 }) {
              Text('新建场景')
                .fontSize(12)
                .fontWeight(FontWeight.Medium)
                .fontColor(AppTheme.TEXT)
                .width('100%')
              TextInput({ text: this.newName, placeholder: '例如：会客模式' })
                .height(40)
                .fontSize(13)
                .fontColor(AppTheme.TEXT)
                .placeholderColor(AppTheme.TEXT_MUTE)
                .backgroundColor(AppTheme.CARD_ALT)
                .borderRadius(10)
                .onChange((value: string) => {
                  this.newName = value;
                })
              Row({ space: 10 }) {
                Text('取消')
                  .fontSize(12)
                  .fontColor(AppTheme.TEXT_SUB)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .borderRadius(10)
                  .border({ width: 1, color: AppTheme.BORDER })
                  .onClick(() => {
                    this.showCreate = false;
                    this.newName = '';
                  })
                Text('创建')
                  .fontSize(12)
                  .fontColor(AppTheme.BG)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .borderRadius(10)
                  .backgroundColor(AppTheme.ACCENT)
                  .onClick(() => {
                    if (this.newName.length === 0) {
                      promptAction.showToast({ message: '请输入场景名称', duration: 1500 });
                      return;
                    }
                    this.repo.addScene(this.newName, '✨', AppTheme.BLUE);
                    this.newName = '';
                    this.showCreate = false;
                    this.sync();
                  })
              }
              .width('100%')
            }
            .width('100%')
            .padding(14)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.CARD)
            .border({ width: 1, color: AppTheme.BORDER })
          } else {
            Row() {
              Text('+ 新建场景')
                .fontSize(12)
                .fontColor(AppTheme.ACCENT)
                .onClick(() => {
                  this.showCreate = true;
                })
              Blank()
              Text('点「编排」可增删场景动作')
                .fontSize(10)
                .fontColor(AppTheme.TEXT_MUTE)
            }
            .width('100%')
          }

          // 场景列表
          ForEach(this.scenes, (scene: Scene) => {
            Column({ space: 10 }) {
              Row({ space: 10 }) {
                Text(scene.icon)
                  .fontSize(20)
                  .width(44)
                  .height(44)
                  .textAlign(TextAlign.Center)
                  .borderRadius(12)
                  .backgroundColor(scene.accent + '26')
                Column({ space: 4 }) {
                  Text(scene.name)
                    .fontSize(15)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppTheme.TEXT)
                  Text(scene.actions.length.toString() + ' 个动作' + (scene.preset ? ' · 内置场景' : ''))
                    .fontSize(10)
                    .fontColor(AppTheme.TEXT_MUTE)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('执行')
                  .fontSize(11)
                  .fontColor(AppTheme.BG)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .borderRadius(10)
                  .backgroundColor(scene.accent)
                  .onClick(() => {
                    this.repo.applyScene(scene.id);
                    promptAction.showToast({ message: '已执行「' + scene.name + '」', duration: 1500 });
                    this.sync();
                  })
                Text(this.expandedId === scene.id ? '收起' : '编排')
                  .fontSize(10)
                  .fontColor(AppTheme.TEXT_SUB)
                  .padding({ left: 8, right: 8, top: 5, bottom: 5 })
                  .borderRadius(8)
                  .border({ width: 1, color: AppTheme.BORDER })
                  .margin({ left: 6 })
                  .onClick(() => {
                    this.expandedId = this.expandedId === scene.id ? '' : scene.id;
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              Text(this.actionSummary(scene))
                .fontSize(10)
                .fontColor(AppTheme.TEXT_SUB)
                .width('100%')
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              if (this.expandedId === scene.id) {
                Divider().color(AppTheme.BORDER)
                Column({ space: 8 }) {
                  Text('动作编排')
                    .fontSize(11)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(AppTheme.TEXT)
                    .width('100%')
                  if (scene.actions.length === 0) {
                    Text('该场景还没有动作')
                      .fontSize(10)
                      .fontColor(AppTheme.TEXT_MUTE)
                      .width('100%')
                  }
                  ForEach(scene.actions, (action: RuleAction, index: number) => {
                    Row({ space: 8 }) {
                      Text((index + 1).toString())
                        .fontSize(9)
                        .fontColor(AppTheme.ACCENT)
                        .width(18)
                        .height(18)
                        .textAlign(TextAlign.Center)
                        .borderRadius(9)
                        .backgroundColor('#173A33')
                      Text(RuleFormatter.actionText(action, this.repo.devices, this.repo.scenes))
                        .fontSize(11)
                        .fontColor(AppTheme.TEXT_SUB)
                        .layoutWeight(1)
                        .maxLines(2)
                        .textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text('删除')
                        .fontSize(10)
                        .fontColor(AppTheme.RED)
                        .onClick(() => {
                          this.repo.removeSceneAction(scene.id, action.id);
                          this.sync();
                        })
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)
                  }, (action: RuleAction) => scene.id + action.id)

                  Divider().color(AppTheme.BORDER)

                  Row() {
                    Text('添加动作')
                      .fontSize(11)
                      .fontColor(AppTheme.TEXT)
                      .layoutWeight(1)
                    Text('删除场景')
                      .fontSize(10)
                      .fontColor(AppTheme.RED)
                      .onClick(() => {
                        this.confirmDelete(scene);
                      })
                  }
                  .width('100%')

                  Select(this.deviceOptions())
                    .selected(this.addDeviceIndex)
                    .value(this.currentDeviceName())
                    .font({ size: 12 })
                    .fontColor(AppTheme.TEXT)
                    .backgroundColor(AppTheme.CARD_ALT)
                    .width('100%')
                    .onSelect((index: number) => {
                      this.addDeviceIndex = index;
                    })

                  Row() {
                    this.actionTypeChip(ACTION_ON, '开启')
                    this.actionTypeChip(ACTION_OFF, '关闭')
                    this.actionTypeChip(ACTION_BRIGHT, '亮度')
                    this.actionTypeChip(ACTION_TEMP, '温度')
                    this.actionTypeChip(ACTION_CURTAIN, '开合')
                  }
                  .width('100%')

                  if (this.addType === ACTION_BRIGHT) {
                    Row() {
                      Text('亮度 ' + this.addValue.toString() + '%')
                        .fontSize(10)
                        .fontColor(AppTheme.TEXT_SUB)
                        .width(80)
                      Slider({ value: this.addValue, min: 1, max: 100, step: 1 })
                        .layoutWeight(1)
                        .selectedColor(AppTheme.AMBER)
                        .trackColor(AppTheme.CARD_ALT)
                        .onChange((value: number) => {
                          this.addValue = Math.round(value);
                        })
                    }
                    .width('100%')
                  }
                  if (this.addType === ACTION_TEMP) {
                    Row() {
                      Text('温度 ' + this.addValue.toString() + '℃')
                        .fontSize(10)
                        .fontColor(AppTheme.TEXT_SUB)
                        .width(80)
                      Slider({ value: this.addValue, min: 16, max: 30, step: 1 })
                        .layoutWeight(1)
                        .selectedColor(AppTheme.BLUE)
                        .trackColor(AppTheme.CARD_ALT)
                        .onChange((value: number) => {
                          this.addValue = Math.round(value);
                        })
                    }
                    .width('100%')
                  }
                  if (this.addType === ACTION_CURTAIN) {
                    Row() {
                      Text('开合 ' + this.addValue.toString() + '%')
                        .fontSize(10)
                        .fontColor(AppTheme.TEXT_SUB)
                        .width(80)
                      Slider({ value: this.addValue, min: 0, max: 100, step: 1 })
                        .layoutWeight(1)
                        .selectedColor(AppTheme.PURPLE)
                        .trackColor(AppTheme.CARD_ALT)
                        .onChange((value: number) => {
                          this.addValue = Math.round(value);
                        })
                    }
                    .width('100%')
                  }

                  Text('添加到场景')
                    .fontSize(11)
                    .fontColor(AppTheme.BG)
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .padding({ top: 8, bottom: 8 })
                    .borderRadius(10)
                    .backgroundColor(AppTheme.ACCENT)
                    .onClick(() => {
                      const action = this.buildAction();
                      this.repo.addSceneAction(scene.id, action);
                      promptAction.showToast({ message: '动作已添加', duration: 1500 });
                      this.sync();
                    })
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
              }
            }
            .width('100%')
            .padding(14)
            .borderRadius(AppTheme.RADIUS_CARD)
            .backgroundColor(AppTheme.CARD)
            .border({ width: 1, color: AppTheme.BORDER })
          }, (scene: Scene) => scene.id + scene.name + scene.actions.length.toString() + this.expandedId)
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 6, bottom: 20 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG)
  }
}
