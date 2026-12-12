import { RouteParam, KitchenTimer } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from '../components/AppIcon';
import { AppMotion } from '../utils/Motion';
import { TimerStore } from '../utils/TimerStore';
import { AppNavigator } from '../utils/AppNavigator';
import { LengthMetrics, promptAction } from '@kit.ArkUI';

export interface TimerParam extends RouteParam {
  minutes: number;
  label: string;
  taskId: number;
}

export function formatTimerTime(seconds: number): string {
  const safe = Math.max(0, Math.round(seconds));
  const hours = Math.floor(safe / 3600);
  const minutes = Math.floor((safe % 3600) / 60);
  const secs = safe % 60;
  const mm = String(minutes).padStart(2, '0');
  const ss = String(secs).padStart(2, '0');
  return hours > 0 ? `${String(hours).padStart(2, '0')}:${mm}:${ss}` : `${mm}:${ss}`;
}

function timerStatus(task: KitchenTimer): string {
  if (task.finished) {
    return '时间到';
  }
  if (task.running) {
    return '正在计时';
  }
  if (task.remainingSeconds !== task.totalSeconds) {
    return '已暂停';
  }
  return '待开始';
}

@Component
export struct TimerDetail {
  @Prop taskId: number = 0;
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('kitchenTimers') tasks: KitchenTimer[] = [];
  @State compact: boolean = false;
  @Consume('navStack') navStack: NavPathStack;
  onBack: () => void = () => {};

  task(): KitchenTimer | undefined {
    return this.tasks.find((item: KitchenTimer) => item.id === this.taskId);
  }

  progress(task: KitchenTimer): number {
    if (task.totalSeconds <= 0) {
      return 0;
    }
    return Math.max(0, Math.min(1, task.remainingSeconds / task.totalSeconds)) * 100;
  }

  remove(task: KitchenTimer): void {
    promptAction.showDialog({
      title: '删除计时',
      message: task.label || formatTimerTime(task.totalSeconds),
      buttons: [
        { text: '取消', color: AppTheme.secondary(this.dark) },
        { text: '删除', color: AppTheme.primary }
      ]
    }).then((result) => {
      if (result.index === 1) {
        TimerStore.remove(task.id);
        this.onBack();
      }
    }).catch(() => {});
  }

  @Builder
  circleButton(icon: string, label: string, onTap: () => void) {
    Column({ space: 7 }) {
      Stack() {
        Circle({ width: 54, height: 54 }).fill(AppTheme.surface(this.dark))
        AppIcon({ name: icon, iconSize: 25, color: AppTheme.secondary(this.dark) })
      }
      Text(label).fontSize(11).fontColor(AppTheme.secondary(this.dark))
    }
    .onClick(onTap)
  }

  build() {
    if (this.task() === undefined) {
      Column({ space: 18 }) {
        Text('计时已删除').fontSize(18).fontColor(AppTheme.text(this.dark))
        Button('返回').onClick(() => this.onBack())
      }.width('100%').height('100%').justifyContent(FlexAlign.Center)
    } else {
      Scroll() {
        Column({ space: 22 }) {
          Row() {
            Stack() {
              Circle({ width: 46, height: 46 }).fill(AppTheme.surface(this.dark))
              AppIcon({ name: 'arrowLeft', iconSize: 23, color: AppTheme.text(this.dark) })
            }.onClick(() => this.onBack()).accessibilityText('返回计时列表')
            Blank()
            Stack() {
              Circle({ width: 46, height: 46 }).fill(AppTheme.surface(this.dark))
              AppIcon({ name: 'trash', iconSize: 22, color: AppTheme.muted(this.dark) })
            }.onClick(() => this.remove(this.task() as KitchenTimer)).accessibilityText('删除计时')
          }.width('100%')

          Column({ space: 7 }) {
            Text(this.task()?.label || '厨房计时')
              .fontSize(20).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.text(this.dark)).maxLines(2).textAlign(TextAlign.Center)
            Text(timerStatus(this.task() as KitchenTimer))
              .fontSize(11).letterSpacing(1.2)
              .fontColor(this.task()?.finished ? AppTheme.sage : AppTheme.primary)
          }.width('100%').alignItems(HorizontalAlign.Center)

          Stack() {
            Progress({ value: this.progress(this.task() as KitchenTimer), total: 100, type: ProgressType.Ring })
              .width(this.compact ? 246 : 286).height(this.compact ? 246 : 286)
              .color(this.task()?.finished ? AppTheme.sage : AppTheme.primary)
              .backgroundColor(AppTheme.soft(this.dark))
              .style({ strokeWidth: 12, enableSmoothEffect: true })
            Column({ space: 13 }) {
              Stack() {
                Circle({ width: 54, height: 54 })
                  .fill(this.task()?.finished ? AppTheme.sageSoft(this.dark) : AppTheme.primarySoft(this.dark))
                AppIcon({
                  name: this.task()?.finished ? 'check' : 'timer',
                  iconSize: 29,
                  color: this.task()?.finished ? AppTheme.sage : AppTheme.primary
                })
              }
              Text(formatTimerTime(this.task()?.remainingSeconds ?? 0))
                .fontSize(this.compact ? 46 : 56).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
                .fontColor(this.task()?.finished ? AppTheme.sage : AppTheme.text(this.dark))
              Text(`共 ${formatTimerTime(this.task()?.totalSeconds ?? 0)}`)
                .fontSize(12).fontColor(AppTheme.muted(this.dark))
            }
          }.width(this.compact ? 260 : 300).height(this.compact ? 260 : 300).alignContent(Alignment.Center)

          Row({ space: this.compact ? 12 : 26 }) {
            this.circleButton('minus', '1 分钟', () => TimerStore.adjust(this.taskId, -60))
            Button(this.task()?.finished ? '再计一次' : this.task()?.running ? '暂停' :
              (this.task()?.remainingSeconds !== this.task()?.totalSeconds ? '继续' : '开始'))
              .width(this.compact ? 126 : 142).height(62).fontSize(18).fontWeight(FontWeight.Medium)
              .backgroundColor(this.task()?.finished ? AppTheme.sage : AppTheme.primary)
              .borderRadius(22)
              .onClick(() => TimerStore.toggle(this.taskId))
            this.circleButton('plus', '1 分钟', () => TimerStore.adjust(this.taskId, 60))
          }.width('100%').justifyContent(FlexAlign.Center)

          Row({ space: 12 }) {
            Button('重置')
              .height(46).layoutWeight(1).fontSize(14)
              .backgroundColor(AppTheme.surface(this.dark)).fontColor(AppTheme.secondary(this.dark))
              .onClick(() => TimerStore.reset(this.taskId))
            if ((this.task()?.recipeId ?? 0) > 0) {
              Button('查看菜谱')
                .height(46).layoutWeight(1).fontSize(14)
                .backgroundColor(AppTheme.sageSoft(this.dark)).fontColor(AppTheme.sage)
                .onClick(() => AppNavigator.recipe(this.navStack, this.task()?.recipeId ?? 0))
            }
          }.width('100%').constraintSize({ maxWidth: 420 })
        }
        .width('100%').constraintSize({ maxWidth: 560 })
        .padding({ left: 22, right: 22, top: 8, bottom: 30 })
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%').layoutWeight(1).scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring).align(Alignment.Top)
      .onAreaChange((_oldArea: Area, newArea: Area) => {
        this.compact = Number(newArea.width) < 380;
      })
    }
  }
}

@Component
export struct TimerPanel {
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('kitchenTimers') tasks: KitchenTimer[] = [];
  @State selectedId: number = 0;
  @State draftMinutes: number = 10;
  @State draftLabel: string = '';
  private readonly presets: number[] = [1, 3, 5, 10, 15, 20, 30, 60];

  startTimer(): void {
    const label = this.draftLabel.trim();
    const task = TimerStore.create(this.draftMinutes, label, 0);
    if (task === null) {
      return;
    }
    TimerStore.start(task.id);
    this.draftLabel = '';
    AppMotion.run(this.getUIContext(), AppMotion.easeParam(220), () => {
      this.selectedId = (task as KitchenTimer).id;
    });
  }

  @Builder
  presetChip(minutes: number) {
    Text(`${minutes} 分`)
      .fontSize(13).fontWeight(this.draftMinutes === minutes ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(this.draftMinutes === minutes ? Color.White : AppTheme.secondary(this.dark))
      .textAlign(TextAlign.Center).height(42)
      .backgroundColor(this.draftMinutes === minutes ? AppTheme.primary : AppTheme.soft(this.dark))
      .borderRadius(14)
      .layoutWeight(1)
      .onClick(() => {
        AppMotion.run(this.getUIContext(), AppMotion.springParam(0.26, 0.88), () => {
          this.draftMinutes = minutes;
        });
      })
  }

  @Builder
  newTimerCard() {
    Column({ space: 18 }) {
      Row() {
        Text('新建计时').fontSize(20).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.text(this.dark)).layoutWeight(1)
        Stack() {
          Circle({ width: 46, height: 46 }).fill(AppTheme.primarySoft(this.dark))
          AppIcon({ name: 'timer', iconSize: 25, color: AppTheme.primary })
        }
      }.width('100%')

      Row({ space: 18 }) {
        Stack() {
          Circle({ width: 48, height: 48 }).fill(AppTheme.soft(this.dark))
          AppIcon({ name: 'minus', iconSize: 23, color: this.draftMinutes > 1 ? AppTheme.text(this.dark) : AppTheme.muted(this.dark) })
        }.onClick(() => {
          this.draftMinutes = Math.max(1, this.draftMinutes - 1);
        }).accessibilityText('减少一分钟')

        Text(formatTimerTime(this.draftMinutes * 60))
          .fontSize(52).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.text(this.dark)).layoutWeight(1).textAlign(TextAlign.Center)

        Stack() {
          Circle({ width: 48, height: 48 }).fill(AppTheme.soft(this.dark))
          AppIcon({ name: 'plus', iconSize: 23, color: this.draftMinutes < 240 ? AppTheme.text(this.dark) : AppTheme.muted(this.dark) })
        }.onClick(() => {
          this.draftMinutes = Math.min(240, this.draftMinutes + 1);
        }).accessibilityText('增加一分钟')
      }.width('100%').justifyContent(FlexAlign.Center)

      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
        ForEach(this.presets, (minutes: number) => {
          Text(`${minutes} 分`)
            .fontSize(12).textAlign(TextAlign.Center).height(36)
            .padding({ left: 12, right: 12 })
            .fontColor(this.draftMinutes === minutes ? Color.White : AppTheme.secondary(this.dark))
            .backgroundColor(this.draftMinutes === minutes ? AppTheme.primary : AppTheme.soft(this.dark))
            .borderRadius(13)
            .onClick(() => { this.draftMinutes = minutes; })
        }, (minutes: number) => `preset-${minutes}`)
      }.width('100%')

      TextInput({ text: this.draftLabel, placeholder: '计时名称' })
        .height(46).fontSize(13).maxLength(40)
        .backgroundColor(AppTheme.bg(this.dark)).borderRadius(14)
        .fontColor(AppTheme.text(this.dark)).placeholderColor(AppTheme.muted(this.dark))
        .onChange((value: string) => { this.draftLabel = value; })

      Button('开始计时')
        .width('100%').height(52).fontSize(16).fontWeight(FontWeight.Medium)
        .backgroundColor(AppTheme.primary).borderRadius(17)
        .onClick(() => this.startTimer())
    }
    .width('100%').padding(20)
    .backgroundColor(AppTheme.surface(this.dark)).borderRadius(24)
  }

  @Builder
  taskCard(task: KitchenTimer) {
    Row({ space: 14 }) {
      Stack() {
        Progress({ value: this.taskProgress(task), total: 100, type: ProgressType.Ring })
          .width(62).height(62)
          .color(task.finished ? AppTheme.sage : AppTheme.primary)
          .backgroundColor(AppTheme.soft(this.dark))
          .style({ strokeWidth: 5, enableSmoothEffect: true })
        AppIcon({
          name: task.finished ? 'check' : task.running ? 'pause' : 'timer',
          iconSize: 22,
          color: task.finished ? AppTheme.sage : AppTheme.primary
        })
      }.width(62).height(62)

      Column({ space: 5 }) {
        Text(task.label || '厨房计时').fontSize(15).fontWeight(FontWeight.Medium)
          .fontColor(task.finished ? AppTheme.sage : AppTheme.text(this.dark))
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        Text(formatTimerTime(task.remainingSeconds))
          .fontSize(25).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(task.finished ? AppTheme.sage : AppTheme.text(this.dark))
        Text(timerStatus(task)).fontSize(10).fontColor(AppTheme.muted(this.dark))
      }.layoutWeight(1).alignItems(HorizontalAlign.Start)

      Column({ space: 10 }) {
        Stack() {
          Circle({ width: 46, height: 46 })
            .fill(task.finished ? AppTheme.sage : AppTheme.primary)
          AppIcon({
            name: task.finished ? 'reset' : task.running ? 'pause' : 'play',
            iconSize: 22,
            color: '#FFFFFF'
          })
        }.onClick(() => TimerStore.toggle(task.id)).accessibilityText('暂停或继续计时')
        AppIcon({ name: 'arrowRight', iconSize: 18, color: AppTheme.muted(this.dark) })
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%').padding(16)
    .backgroundColor(task.finished ? AppTheme.sageSoft(this.dark) : AppTheme.surface(this.dark))
    .borderRadius(20)
    .onClick(() => {
      AppMotion.run(this.getUIContext(), AppMotion.easeParam(180), () => {
        this.selectedId = task.id;
      });
    })
  }

  taskProgress(task: KitchenTimer): number {
    if (task.totalSeconds <= 0) {
      return 0;
    }
    return Math.max(0, Math.min(1, task.remainingSeconds / task.totalSeconds)) * 100;
  }

  build() {
    if (this.selectedId > 0) {
      TimerDetail({ taskId: this.selectedId, onBack: () => { this.selectedId = 0; } })
    } else {
      Scroll() {
        Column({ space: 18 }) {
          this.newTimerCard()

          if (this.tasks.length > 0) {
            Row() {
              Text('计时任务').fontSize(19).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
                .fontColor(AppTheme.text(this.dark)).layoutWeight(1)
              Text(`${this.tasks.filter((task: KitchenTimer) => task.running).length} 个进行中`)
                .fontSize(11).fontColor(AppTheme.muted(this.dark))
              if (this.tasks.some((task: KitchenTimer) => task.finished)) {
                Text('清除已完成').fontSize(11).fontColor(AppTheme.sage).margin({ left: 12 })
                  .onClick(() => TimerStore.clearFinished())
              }
            }.width('100%').margin({ top: 4 })

            ForEach(this.tasks, (task: KitchenTimer) => {
              this.taskCard(task)
            }, (task: KitchenTimer) => `timer-${task.id}-${task.remainingSeconds}-${task.running}-${task.finished}`)
          }
        }
        .width('100%').constraintSize({ maxWidth: 680 })
        .padding({ top: 4, bottom: 28 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%').layoutWeight(1).scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring).align(Alignment.Top)
    }
  }
}

@Component
export struct TimerPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: TimerParam = { id: 0, minutes: 10, label: '', taskId: 0 };
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Column() {
      TimerDetail({ taskId: this.param.taskId, onBack: () => this.navStack.pop() })
    }
    .width('100%').height('100%')
    .backgroundColor(AppTheme.bg(this.dark))
  }
}
