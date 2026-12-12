import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { font, window } from '@kit.ArkUI';
import { AppStore } from '../utils/Store';
import { TimerStore } from '../utils/TimerStore';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStore.init(this.context);
    TimerStore.init(this.context);
    font.registerFont({
      familyName: 'Cook Serif',
      familySrc: $rawfile('fonts/recipe-serif.otf')
    });
  }

  onDestroy(): void {
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (!err.code) {
        AppStore.applySystemBars(AppStorage.get<boolean>('darkMode') ?? false);
      }
    });
  }

  onWindowStageDestroy(): void {
  }

  onForeground(): void {
    TimerStore.resumeAll();
  }

  onBackground(): void {
  }
}
