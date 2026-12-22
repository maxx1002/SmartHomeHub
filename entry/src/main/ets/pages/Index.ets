import { promptAction, router } from '@kit.ArkUI';
import { AppConstants } from '../common/AppConstants';
import { AppTheme } from '../common/AppTheme';
import { DateUtil } from '../common/DateUtil';
import { DeviceCard } from '../components/DeviceCard';
import { SceneCard } from '../components/SceneCard';
import { StatCard } from '../components/StatCard';
import { Device } from '../model/DeviceModels';
import { RoomInfo, Rooms } from '../model/RoomModels';
import { Scene } from '../model/SceneModels';
import { HomeRepository } from '../service/HomeRepository';

/**
 * 总控台首页
 */
@Entry
@Component
struct Index {
  @StorageLink('revision') @Watch('onDataChanged') revision: number = 0;
  @State devices: Device[] = [];
  @State scenes: Scene[] = [];
  @State roomId: string = Rooms.ALL;
  @State familyName: string = '我的家';
  @State sceneName: string = '自由控制';
  @State temperature: string = '--';
  @State humidity: string = '--';
  @State comfort: string = '舒适';
  @State presenceText: string = '';
  @State onlineText: string = '';
  @State energyText: string = '';
  @State triggerText: string = '';
  @State clockText: string = '';
  @State sceneActiveId: string = '';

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
    const repo = this.repo;
    this.devices = repo.devicesOfRoom(this.roomId).slice();
    this.scenes = repo.scenes.slice();
    this.familyName = repo.settings.familyName;
    this.sceneName = repo.activeSceneName;
    this.temperature = DateUtil.round1(repo.sensor.temperature);
    this.humidity = repo.sensor.humidity.toString();
    this.comfort = repo.sensor.comfortText;
    this.presenceText = repo.sensor.presenceText;
    this.onlineText = repo.onlineCount.toString() + '/' + repo.devices.length.toString();
    this.energyText = DateUtil.round2(repo.totalEnergy);
    this.triggerText = repo.ruleTriggerTotal.toString();
    this.clockText = DateUtil.nowLabel() + ' · ' + DateUtil.timeOf(Date.now());
    this.sceneActiveId = repo.activeSceneIds.length > 0 ? repo.activeSceneIds[0] : '';
  }

  private changeRoom(roomId: string): void {
    this.roomId = roomId;
    this.devices = this.repo.devicesOfRoom(roomId).slice();
  }

  private runScene(sceneId: string): void {
    const scene = this.repo.findScene(sceneId);
    if (scene === undefined) {
      return;
    }
    this.repo.applyScene(sceneId);
    promptAction.showToast({ message: '已执行「' + scene.name + '」', duration: 1500 });
  }

  @Builder
  roomPill(roomId: string, label: string) {
    Text(label)
      .fontSize(11)
      .fontColor(this.roomId === roomId ? AppTheme.TEXT : AppTheme.TEXT_SUB)
      .padding({ left: 14, right: 14, top: 7, bottom: 7 })
      .borderRadius(14)
      .backgroundColor(this.roomId === roomId ? AppTheme.ACCENT : AppTheme.CARD)
      .border({ width: 1, color: this.roomId === roomId ? AppTheme.ACCENT : AppTheme.BORDER })
      .onClick(() => {
        this.changeRoom(roomId);
      })
  }

  @Builder
  navItem(icon: string, label: string, url: string) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(17)
      Text(label)
        .fontSize(9)
        .fontColor(AppTheme.TEXT_SUB)
    }
    .layoutWeight(1)
    .padding({ top: 6, bottom: 4 })
    .onClick(() => {
      router.pushUrl({ url: url });
    })
  }

  build() {
    Column() {
      // ---------------- 顶部状态
      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Row({ space: 6 }) {
            Text('🏡')
              .fontSize(16)
            Text(this.familyName)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.TEXT)
          }
          Text(this.clockText)
            .fontSize(10)
            .fontColor(AppTheme.TEXT_MUTE)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column({ space: 3 }) {
          Text(this.temperature + '℃')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.ACCENT)
          Text(this.humidity + '% · ' + this.comfort)
            .fontSize(9)
            .fontColor(AppTheme.TEXT_SUB)
        }
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .borderRadius(14)
        .backgroundColor(AppTheme.CARD)
        .border({ width: 1, color: AppTheme.BORDER })
        .alignItems(HorizontalAlign.End)

        Text('⚙')
          .fontSize(16)
          .width(34)
          .height(34)
          .textAlign(TextAlign.Center)
          .borderRadius(17)
          .backgroundColor(AppTheme.CARD)
          .onClick(() => {
            router.pushUrl({ url: 'pages/SettingsPage' });
          })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 14, bottom: 10 })
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: 14 }) {
          // ---------------- 场景横滑
          Row() {
            Text('情景模式')
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor(AppTheme.TEXT)
            Blank()
            Text('管理 ›')
              .fontSize(11)
              .fontColor(AppTheme.TEXT_SUB)
              .onClick(() => {
                router.pushUrl({ url: 'pages/ScenesPage' });
              })
          }
          .width('100%')
          .padding({ left: 18, right: 18 })

          Scroll() {
            Row({ space: 10 }) {
              ForEach(this.scenes, (scene: Scene) => {
                SceneCard({
                  sceneId: scene.id,
                  name: scene.name,
                  icon: scene.icon,
                  accent: scene.accent,
                  actionCount: scene.actionCount,
                  active: this.sceneActiveId === scene.id,
                  onRun: (id: string) => {
                    this.runScene(id);
                  },
                  onManage: (id: string) => {
                    router.pushUrl({ url: 'pages/ScenesPage' });
                  }
                })
              }, (scene: Scene) => scene.id + scene.name + scene.actionCount.toString())
            }
            .padding({ left: 18, right: 18 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          // ---------------- 指标
          Row({ space: 10 }) {
            StatCard({ label: '在线设备', value: this.onlineText, unit: '台', accent: AppTheme.BLUE, hint: '传感器在线' })
            StatCard({ label: '今日能耗', value: this.energyText, unit: 'kWh', accent: AppTheme.AMBER, hint: '全屋累计' })
            StatCard({ label: '规则联动', value: this.triggerText, unit: '次', accent: AppTheme.ACCENT, hint: this.presenceText })
          }
          .width('100%')
          .padding({ left: 18, right: 18 })

          // ---------------- 房间筛选
          Scroll() {
            Row({ space: 8 }) {
              this.roomPill(Rooms.ALL, '全部')
              ForEach(Rooms.LIST, (room: RoomInfo) => {
                this.roomPill(room.id, room.icon + ' ' + room.name)
              }, (room: RoomInfo) => room.id)
            }
            .padding({ left: 18, right: 18 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')

          // ---------------- 设备网格
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.devices, (device: Device) => {
              Column() {
                DeviceCard({
                  deviceId: device.id,
                  name: device.name,
                  icon: device.iconText,
                  accent: device.accentColor,
                  roomLabel: device.roomName,
                  stateLabel: device.stateText,
                  powerOn: device.power,
                  controllable: device.controllable,
                  onToggle: (id: string) => {
                    this.repo.toggleDevice(id);
                  },
                  onOpen: (id: string) => {
                    router.pushUrl({ url: 'pages/DeviceDetailPage', params: { deviceId: id } });
                  }
                })
              }
              .width('48.2%')
              .margin({ bottom: 12 })
            }, (device: Device) => device.id + device.power.toString() + device.stateText)
          }
          .width('100%')
          .padding({ left: 18, right: 18 })

          Text('数据由模拟环境实时驱动，关闭应用后状态仍会保留')
            .fontSize(9)
            .fontColor(AppTheme.TEXT_MUTE)
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ bottom: 16, left: 18, right: 18 })
        }
        .width('100%')
        .padding({ top: 4 })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .width('100%')
      .align(Alignment.Top)

      // ---------------- 底部导航
      Row() {
        this.navItem('🧩', '规则', 'pages/RulesPage')
        this.navItem('🎛', '仿真', 'pages/SimulationPage')
        this.navItem('📜', '日志', 'pages/LogsPage')
        this.navItem('📊', '统计', 'pages/StatsPage')
        this.navItem('⚙', '设置', 'pages/SettingsPage')
      }
      .width('100%')
      .padding({ top: 6, bottom: 8, left: 8, right: 8 })
      .backgroundColor('#0C1526')
      .border({ width: { top: 1 }, color: AppTheme.BORDER })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppTheme.BG)
  }
}
