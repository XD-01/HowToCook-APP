import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { notificationManager } from '@kit.NotificationKit';
import { vibrator } from '@kit.SensorServiceKit';
import { common } from '@kit.AbilityKit';
import { promptAction } from '@kit.ArkUI';
import { KitchenTimer } from '../models/Models';
import { AppStore } from './Store';

const MAX_TIMERS = 12;
const MAX_SECONDS = 240 * 60;
const MIN_SECONDS = 1;

export class TimerStore {
  private static items: KitchenTimer[] = [];
  private static reminderIds: Map<number, number> = new Map<number, number>();
  private static ticker: number = -1;
  private static nextId: number = 1;
  private static initialized: boolean = false;
  private static context: common.UIAbilityContext | null = null;
  private static notifying: boolean = false;
  private static notificationPermission: Promise<void> | null = null;
  private static reminderVersions: Map<number, number> = new Map<number, number>();

  static init(context: common.UIAbilityContext): void {
    TimerStore.context = context;
    if (TimerStore.initialized) {
      return;
    }
    TimerStore.initialized = true;
    TimerStore.restore();
    TimerStore.reconcileSystemReminders();
    if (TimerStore.items.some((item: KitchenTimer) => item.running)) {
      TimerStore.startTicker();
    }
    TimerStore.tick();
  }

  static timers(): KitchenTimer[] {
    return TimerStore.items;
  }

  static activeCount(): number {
    return TimerStore.items.filter((item: KitchenTimer) => item.running && !item.finished).length;
  }

  static byId(id: number): KitchenTimer | undefined {
    return TimerStore.items.find((item: KitchenTimer) => item.id === id);
  }

  static create(minutes: number, label: string, recipeId: number = 0): KitchenTimer | null {
    if (TimerStore.items.length >= MAX_TIMERS) {
      promptAction.showToast({ message: '最多同时保留 12 个计时任务，请先删除不需要的任务' });
      return null;
    }
    const seconds = TimerStore.normalizeMinutes(minutes);
    const now = Date.now();
    const task: KitchenTimer = {
      id: TimerStore.nextId++,
      recipeId: recipeId,
      label: label.trim().slice(0, 120),
      totalSeconds: seconds,
      remainingSeconds: seconds,
      running: false,
      endAt: 0,
      finished: false,
      createdAt: now
    };
    TimerStore.items = [task, ...TimerStore.items].slice(0, MAX_TIMERS);
    AppStorage.setOrCreate<KitchenTimer[]>('kitchenTimers', TimerStore.items.slice());
    TimerStore.persist();
    return task;
  }

  static start(id: number): void {
    const task = TimerStore.byId(id);
    if (!task || task.finished || task.running || task.remainingSeconds <= 0) {
      return;
    }
    task.endAt = Date.now() + task.remainingSeconds * 1000;
    task.running = true;
    TimerStore.requestNotificationPermission().then(() => {
      if (TimerStore.byId(task.id) === task && task.running && task.endAt > 0) {
        TimerStore.publishReminder(task);
      }
    });
    TimerStore.commit();
    TimerStore.startTicker();
    TimerStore.tick();
  }

  static pause(id: number): void {
    const task = TimerStore.byId(id);
    if (!task) {
      return;
    }
    if (task.running) {
      task.remainingSeconds = Math.max(0, Math.ceil((task.endAt - Date.now()) / 1000));
    }
    task.running = false;
    task.endAt = 0;
    TimerStore.cancelReminder(id);
    TimerStore.commit();
  }

  static toggle(id: number): void {
    const task = TimerStore.byId(id);
    if (!task) {
      return;
    }
    if (task.finished) {
      TimerStore.restart(id);
    } else if (task.running) {
      TimerStore.pause(id);
    } else {
      TimerStore.start(id);
    }
  }

  static reset(id: number): void {
    const task = TimerStore.byId(id);
    if (!task) {
      return;
    }
    task.running = false;
    task.finished = false;
    task.endAt = 0;
    task.remainingSeconds = task.totalSeconds;
    TimerStore.cancelReminder(id);
    TimerStore.commit();
  }

  static restart(id: number): void {
    TimerStore.reset(id);
    TimerStore.start(id);
  }

  static adjust(id: number, deltaSeconds: number): void {
    const task = TimerStore.byId(id);
    if (!task || task.finished) {
      return;
    }
    const nextRemaining = Math.max(MIN_SECONDS, Math.min(MAX_SECONDS, task.remainingSeconds + deltaSeconds));
    const nextTotal = Math.max(nextRemaining, Math.min(MAX_SECONDS, task.totalSeconds + deltaSeconds));
    task.remainingSeconds = nextRemaining;
    task.totalSeconds = Math.max(nextRemaining, nextTotal);
    if (task.running) {
      task.endAt = Date.now() + nextRemaining * 1000;
      TimerStore.publishReminder(task);
    }
    TimerStore.commit();
  }

  static remove(id: number): void {
    TimerStore.cancelReminder(id);
    TimerStore.items = TimerStore.items.filter((item: KitchenTimer) => item.id !== id);
    TimerStore.commit();
  }

  static clearFinished(): void {
    const finished = TimerStore.items.filter((item: KitchenTimer) => item.finished);
    finished.forEach((item: KitchenTimer) => TimerStore.cancelReminder(item.id));
    TimerStore.items = TimerStore.items.filter((item: KitchenTimer) => !item.finished);
    TimerStore.commit();
  }

  static tick(): void {
    if (TimerStore.items.length === 0) {
      TimerStore.stopTicker();
      return;
    }
    const now = Date.now();
    let changed = false;
    let justFinished: KitchenTimer[] = [];
    for (const task of TimerStore.items) {
      if (!task.running || task.finished) {
        continue;
      }
      const remaining = Math.max(0, Math.ceil((task.endAt - now) / 1000));
      if (remaining !== task.remainingSeconds) {
        task.remainingSeconds = remaining;
        changed = true;
      }
      if (remaining <= 0) {
        task.running = false;
        task.finished = true;
        task.endAt = 0;
        task.remainingSeconds = 0;
        changed = true;
        justFinished.push(task);
      }
    }
    if (changed) {
      AppStorage.setOrCreate<KitchenTimer[]>('kitchenTimers', TimerStore.items.slice());
      if (justFinished.length > 0) {
        TimerStore.persist();
      }
    }
    if (justFinished.length > 0) {
      TimerStore.notifyFinished(justFinished);
    }
    if (!TimerStore.items.some((item: KitchenTimer) => item.running)) {
      TimerStore.stopTicker();
    }
  }

  static resumeAll(): void {
    TimerStore.tick();
    if (TimerStore.items.some((item: KitchenTimer) => item.running)) {
      TimerStore.startTicker();
    }
  }

  private static normalizeMinutes(minutes: number): number {
    if (!isFinite(minutes) || minutes <= 0) {
      return 10 * 60;
    }
    return Math.max(MIN_SECONDS, Math.min(MAX_SECONDS, Math.round(minutes * 60)));
  }

  private static startTicker(): void {
    if (TimerStore.ticker >= 0) {
      return;
    }
    TimerStore.ticker = setInterval(() => TimerStore.tick(), 250);
  }

  private static stopTicker(): void {
    if (TimerStore.ticker >= 0) {
      clearInterval(TimerStore.ticker);
      TimerStore.ticker = -1;
    }
  }

  private static commit(): void {
    AppStorage.setOrCreate<KitchenTimer[]>('kitchenTimers', TimerStore.items.slice());
    TimerStore.persist();
  }

  private static persist(): void {
    const data: KitchenTimer[] = TimerStore.items.map((item: KitchenTimer): KitchenTimer => {
      return {
        id: item.id,
        recipeId: item.recipeId,
        label: item.label,
        totalSeconds: item.totalSeconds,
        remainingSeconds: item.remainingSeconds,
        running: item.running,
        endAt: item.endAt,
        finished: item.finished,
        createdAt: item.createdAt
      };
    });
    AppStore.saveTimers(JSON.stringify(data));
  }

  private static restore(): void {
    const raw = AppStore.readTimers();
    if (!raw) {
      return;
    }
    try {
      const parsed = JSON.parse(raw) as KitchenTimer[];
      if (!Array.isArray(parsed)) {
        return;
      }
      const now = Date.now();
      TimerStore.items = parsed.slice(0, MAX_TIMERS).filter((item: KitchenTimer) => {
        return item && typeof item.id === 'number' && typeof item.totalSeconds === 'number';
      }).map((item: KitchenTimer): KitchenTimer => {
        const running = item.running === true && item.endAt > 0;
        const remaining = running ? Math.max(0, Math.ceil((item.endAt - now) / 1000)) :
          Math.max(0, Math.min(MAX_SECONDS, Math.round(item.remainingSeconds)));
        const finished = item.finished === true || remaining <= 0;
        return {
          id: item.id,
          recipeId: item.recipeId ?? 0,
          label: typeof item.label === 'string' ? item.label.slice(0, 120) : '',
          totalSeconds: Math.max(MIN_SECONDS, Math.min(MAX_SECONDS, Math.round(item.totalSeconds))),
          remainingSeconds: remaining,
          running: running && remaining > 0,
          endAt: running ? item.endAt : 0,
          finished: finished,
          createdAt: item.createdAt ?? now
        };
      });
      TimerStore.nextId = TimerStore.items.reduce((max: number, item: KitchenTimer) => Math.max(max, item.id), 0) + 1;
      AppStorage.setOrCreate<KitchenTimer[]>('kitchenTimers', TimerStore.items.slice());
    } catch (_error) {
      TimerStore.items = [];
    }
  }

  private static reconcileSystemReminders(): void {
    reminderAgentManager.getAllValidReminders().then((reminders: reminderAgentManager.ReminderInfo[]) => {
      reminders.forEach((reminder: reminderAgentManager.ReminderInfo) => {
        if (reminder.reminderReq.reminderType === reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER) {
          reminderAgentManager.cancelReminder(reminder.reminderId).catch(() => {});
        }
      });
      TimerStore.items.filter((task: KitchenTimer) => task.running && task.endAt > Date.now()).forEach((task: KitchenTimer) => {
        TimerStore.publishReminder(task);
      });
    }).catch(() => {});
  }

  private static requestNotificationPermission(): Promise<void> {
    if (TimerStore.notificationPermission !== null) {
      return TimerStore.notificationPermission;
    }
    if (TimerStore.context === null) {
      return Promise.resolve();
    }
    TimerStore.notificationPermission = notificationManager.requestEnableNotification(TimerStore.context)
      .then(() => {})
      .catch(() => {});
    return TimerStore.notificationPermission;
  }

  private static publishReminder(task: KitchenTimer): void {
    const seconds = Math.max(1, Math.ceil((task.endAt - Date.now()) / 1000));
    if (seconds > MAX_SECONDS) {
      return;
    }
    TimerStore.cancelReminder(task.id);
    const generation = (TimerStore.reminderVersions.get(task.id) ?? 0) + 1;
    TimerStore.reminderVersions.set(task.id, generation);
    const request: reminderAgentManager.ReminderRequestTimer = {
      reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_TIMER,
      triggerTimeInSeconds: seconds,
      title: '厨房计时结束',
      content: task.label || `${Math.round(task.totalSeconds / 60)} 分钟计时已完成`,
      expiredContent: '请检查火候和食物熟度',
      ringDuration: 8,
      snoozeTimes: 0,
      timeInterval: 30
    };
    reminderAgentManager.publishReminder(request).then((reminderId: number) => {
      if (!task.running || TimerStore.reminderVersions.get(task.id) !== generation) {
        reminderAgentManager.cancelReminder(reminderId).catch(() => {});
        return;
      }
      TimerStore.reminderIds.set(task.id, reminderId);
      TimerStore.persist();
    }).catch(() => {
      // Local foreground countdown remains available when notifications are disabled.
    });
  }

  private static cancelReminder(id: number): void {
    TimerStore.reminderVersions.set(id, (TimerStore.reminderVersions.get(id) ?? 0) + 1);
    const reminderId = TimerStore.reminderIds.get(id);
    if (reminderId === undefined) {
      return;
    }
    TimerStore.reminderIds.delete(id);
    reminderAgentManager.cancelReminder(reminderId).catch(() => {});
  }

  private static notifyFinished(finished: KitchenTimer[]): void {
    finished.forEach((task: KitchenTimer) => {
      TimerStore.cancelReminder(task.id);
      try {
        vibrator.startVibration({ type: 'time', duration: 800 }, { id: 0, usage: 'notification' }).catch(() => {});
      } catch (_error) {
        // Vibration is optional on 2-in-1 devices.
      }
    });
    if (TimerStore.notifying || finished.length === 0) {
      return;
    }
    TimerStore.notifying = true;
    const names = finished.map((task: KitchenTimer) => task.label || '厨房计时').join('、');
    promptAction.showDialog({
      title: '时间到',
      message: names.length > 90 ? `${names.slice(0, 90)}…` : names,
      buttons: [{ text: '知道了', color: '#C64F2D' }]
    }).catch(() => {}).finally(() => {
      TimerStore.notifying = false;
    });
  }
}
