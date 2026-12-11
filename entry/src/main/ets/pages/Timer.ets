import { RouteParam } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppIcon, appIconBox } from '../components/AppIcon';
import { promptAction } from '@kit.ArkUI';
import { vibrator } from '@kit.SensorServiceKit';

export interface TimerParam extends RouteParam {
  minutes: number;
  label: string;
}

@Component
export struct TimerPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: TimerParam = { id: 0, minutes: 10, label: '' };
  @StorageProp('darkMode') dark: boolean = false;
  @State totalSeconds: number = 600;
  @State remainingSeconds: number = 600;
  @State running: boolean = false;
  @State finished: boolean = false;
  private endAt: number = 0;
  private timerId: number = -1;

  aboutToAppear(): void {
    const minutes = this.param.minutes > 0 ? this.param.minutes : 10;
    this.totalSeconds = Math.round(minutes * 60);
    this.remainingSeconds = this.totalSeconds;
  }

  aboutToDisappear(): void {
    this.stopTicking();
  }

  startTicking(): void {
    this.stopTicking();
    this.tick();
    this.timerId = setInterval(() => this.tick(), 250);
  }

  stopTicking(): void {
    if (this.timerId >= 0) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  tick(): void {
    if (!this.running) {
      return;
    }
    const remaining = Math.max(0, Math.ceil((this.endAt - Date.now()) / 1000));
    this.remainingSeconds = remaining;
    if (remaining <= 0) {
      this.running = false;
      this.finished = true;
      this.stopTicking();
      this.notifyFinished();
    }
  }

  notifyFinished(): void {
    promptAction.showDialog({
      title: '时间到',
      buttons: [{ text: '知道了', color: AppTheme.primary }]
    }).catch(() => {});
    try {
      vibrator.startVibration({ type: 'time', duration: 800 }, { id: 0, usage: 'notification' }).catch(() => {});
    } catch (error) {
      // Vibration is optional on devices without a motor or permission.
    }
  }

  toggle(): void {
    if (this.finished) {
      this.reset();
      return;
    }
    if (this.running) {
      this.running = false;
      this.stopTicking();
    } else {
      this.endAt = Date.now() + this.remainingSeconds * 1000;
      this.running = true;
      this.startTicking();
    }
  }

  reset(): void {
    this.running = false;
    this.finished = false;
    this.endAt = 0;
    this.remainingSeconds = this.totalSeconds;
    this.stopTicking();
  }

  adjust(minutes: number): void {
    if (this.running) {
      return;
    }
    this.totalSeconds = Math.max(60, Math.min(240 * 60, this.totalSeconds + minutes * 60));
    this.remainingSeconds = this.totalSeconds;
    this.finished = false;
  }

  timeText(): string {
    const hours = Math.floor(this.remainingSeconds / 3600);
    const minutes = Math.floor((this.remainingSeconds % 3600) / 60);
    const seconds = this.remainingSeconds % 60;
    const mm = String(minutes).padStart(2, '0');
    const ss = String(seconds).padStart(2, '0');
    return hours > 0 ? `${String(hours).padStart(2, '0')}:${mm}:${ss}` : `${mm}:${ss}`;
  }

  build() {
    Column({ space: 16 }) {
      Column({ space: 10 }) {
        Row() {
          Stack() {
            Circle({ width: appIconBox(25), height: appIconBox(25) }).fill(AppTheme.surface(this.dark))
            AppIcon({ name: 'arrowLeft', iconSize: 25, color: AppTheme.text(this.dark) })
          }
          .width(appIconBox(25))
          .height(appIconBox(25))
          .onClick(() => this.navStack.pop())
          .accessibilityText('返回')
          Blank()
        }.width('100%')

        Text('厨房计时器').fontSize(20).lineHeight(28).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).width('100%')
      }.width('100%').alignItems(HorizontalAlign.Start)

      Scroll() {
        Column({ space: 20 }) {
          Stack() {
            Circle({ width: 300, height: 300 })
              .fill(AppTheme.surface(this.dark))
              .stroke(AppTheme.line(this.dark)).strokeWidth(10)
            Circle({ width: 242, height: 242 })
              .position({ x: 29, y: 29 })
              .fill(this.finished ? AppTheme.primarySoft(this.dark) : AppTheme.bg(this.dark))
            Column({ space: 12 }) {
              AppIcon({ name: this.finished ? 'check' : 'timer', iconSize: 38, color: this.finished ? AppTheme.sage : AppTheme.primary })
              Text(this.finished ? '时间到' : this.timeText())
                .fontSize(this.timeText().length > 5 ? 40 : 54)
                .fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
                .fontColor(this.finished ? AppTheme.sage : AppTheme.text(this.dark))
                .textAlign(TextAlign.Center).maxLines(1)
              Text(this.running ? '正在计时' : this.remainingSeconds === this.totalSeconds ? '准备开始' : '已暂停')
                .fontSize(13).lineHeight(20).letterSpacing(1.5).fontColor(AppTheme.secondary(this.dark))
            }.width('100%').alignItems(HorizontalAlign.Center)
          }
          .width('100%').constraintSize({ maxWidth: 300 }).aspectRatio(1)
          .scale({ x: this.running ? 1.015 : 1, y: this.running ? 1.015 : 1 })
          .animation({ duration: 900, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

          if (this.param.label.length > 0) {
            Text(this.param.label)
              .fontSize(14).lineHeight(23).textAlign(TextAlign.Center)
              .fontColor(AppTheme.secondary(this.dark)).width('100%')
          }

          if (this.remainingSeconds !== this.totalSeconds || this.running) {
            Button('重置计时')
              .width('100%').constraintSize({ maxWidth: 360, minHeight: 48 }).fontSize(14)
              .padding({ left: 18, right: 18, top: 12, bottom: 12 })
              .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.text(this.dark))
              .onClick(() => this.reset())
          }

          Row({ space: 12 }) {
            Button('− 1 分钟')
              .constraintSize({ minHeight: 48 }).layoutWeight(1).fontSize(14)
              .padding({ left: 12, right: 12, top: 12, bottom: 12 })
              .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.text(this.dark))
              .enabled(!this.running && this.totalSeconds > 60)
              .onClick(() => this.adjust(-1))
            Button('+ 1 分钟')
              .constraintSize({ minHeight: 48 }).layoutWeight(1).fontSize(14)
              .padding({ left: 12, right: 12, top: 12, bottom: 12 })
              .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.text(this.dark))
              .enabled(!this.running)
              .onClick(() => this.adjust(1))
          }.width('100%').constraintSize({ maxWidth: 360 })

          Button(this.finished ? '再计一次' : this.running ? '暂停' : this.remainingSeconds < this.totalSeconds ? '继续' : '开始计时')
            .width('100%').constraintSize({ maxWidth: 360, minHeight: 56 }).fontSize(17).fontWeight(FontWeight.Medium)
            .padding({ left: 20, right: 20, top: 14, bottom: 14 })
            .backgroundColor(this.finished ? AppTheme.sage : AppTheme.primary)
            .borderRadius(18)
            .onClick(() => this.toggle())
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .padding({ bottom: 24 })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%').height('100%')
    .constraintSize({ maxWidth: 620 })
    .padding({ left: 12, right: 12, top: 14, bottom: 24 })
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
