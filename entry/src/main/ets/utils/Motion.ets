import { curves, UIContext } from '@kit.ArkUI';

/** Shared 120Hz physics-based animation presets and touch feedback helpers. */
export class AppMotion {
  static readonly FRAME_RATE_120: ExpectedFrameRateRange = {
    min: 30,
    max: 120,
    expected: 120
  };

  /** Responsive spring for immediate touch-down feedback with velocity inheritance. */
  static pressParam(): AnimateParam {
    return {
      curve: curves.responsiveSpringMotion(0.14, 0.88, 0.08),
      expectedFrameRateRange: AppMotion.FRAME_RATE_120
    };
  }

  /** Natural spring curve for cards, tabs, modals, and release rebounds. */
  static springParam(response: number = 0.34, dampingFraction: number = 0.88): AnimateParam {
    return {
      curve: curves.springMotion(response, dampingFraction, 0.08),
      expectedFrameRateRange: AppMotion.FRAME_RATE_120
    };
  }

  /** Smooth cubic-bezier deceleration for opacity and timed entrances. */
  static easeParam(duration: number = 220, delay: number = 0): AnimateParam {
    return {
      duration: duration,
      delay: delay,
      curve: curves.cubicBezierCurve(0.22, 1, 0.36, 1),
      expectedFrameRateRange: AppMotion.FRAME_RATE_120
    };
  }

  /** Crisp acceleration curve for brief fade/exit transitions. */
  static exitParam(duration: number = 150): AnimateParam {
    return {
      duration: duration,
      curve: curves.cubicBezierCurve(0.4, 0, 1, 1),
      expectedFrameRateRange: AppMotion.FRAME_RATE_120
    };
  }

  /** Runs a state update inside the UIContext animation scope with 120Hz target frame rate. */
  static run(context: UIContext, param: AnimateParam, updater: () => void): void {
    try {
      context.animateTo(param, updater);
    } catch (_error) {
      updater();
    }
  }

  /** Applies spring press/release feedback while ignoring Move events and duplicate transitions. */
  static onTouchPress(
    event: TouchEvent,
    context: UIContext,
    isPressed: boolean,
    setPressed: (pressed: boolean) => void
  ): void {
    if (event.type === TouchType.Down) {
      if (!isPressed) {
        AppMotion.run(context, AppMotion.pressParam(), () => {
          setPressed(true);
        });
      }
    } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
      if (isPressed) {
        AppMotion.run(context, AppMotion.springParam(0.26, 0.84), () => {
          setPressed(false);
        });
      }
    }
  }
}
