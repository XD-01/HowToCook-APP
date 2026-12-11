import { ContentBlock, Recipe, RecipeImage, RouteParam } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { Pill } from '../components/Common';
import { FavoriteButton } from '../components/RecipeCards';
import { BlockImageView, ContentBlockView } from '../components/ContentBlocks';
import { LengthMetrics } from '@kit.ArkUI';

export interface RecipeParam extends RouteParam {
  id: number;
}

@Component
export struct RecipeDetailPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: RecipeParam = { id: 0 };
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('completedSteps') completed: string[] = [];
  @State tab: number = 0;

  @State showCookingMode: boolean = false;
  @State cookStepIndex: number = 0;
  @State imageFailed: boolean = false;
  @State cookMotion: boolean = false;
  @State stepMotion: boolean = true;
  @State cookFinished: boolean = false;
  @State finishMotion: boolean = false;
  @State startPressed: boolean = false;
  @State contentEnter: boolean = false;
  private switchingStep: boolean = false;

  recipe(): Recipe {
    return Format.recipe(this.param.id);
  }

  steps(): ContentBlock[] {
    return this.recipe().blocks.filter((block: ContentBlock) => block.kind === 'step');
  }

  doneCount(): number {
    return this.steps().filter((block: ContentBlock) => AppStore.isStepDone(this.completed, this.recipe().id, block.id)).length;
  }

  progress(): number {
    return this.steps().length === 0 ? 0 : this.doneCount() / this.steps().length;
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  openTimer(minutes: number, label: string): void {
    AppNavigator.timer(this.navStack, this.recipe().id, minutes, label);
  }

  openCooking(): void {
    const firstUndone = this.steps().findIndex((block: ContentBlock) =>
      !AppStore.isStepDone(this.completed, this.recipe().id, block.id));
    this.cookStepIndex = Math.max(0, firstUndone);
    this.cookFinished = false;
    this.finishMotion = false;
    this.stepMotion = true;
    this.cookMotion = false;
    this.showCookingMode = true;
    animateTo({ duration: 380, curve: Curve.EaseOut }, () => {
      this.cookMotion = true;
    });
  }

  closeCooking(): void {
    animateTo({ duration: 240, curve: Curve.EaseIn }, () => {
      this.cookMotion = false;
    });
    setTimeout(() => {
      this.showCookingMode = false;
    }, 250);
  }

  switchStep(delta: number): void {
    if (this.switchingStep) {
      return;
    }
    const target = this.cookStepIndex + delta;
    if (target < 0 || target >= this.steps().length) {
      return;
    }
    this.switchingStep = true;
    animateTo({ duration: 150, curve: Curve.EaseIn }, () => {
      this.stepMotion = false;
    });
    setTimeout(() => {
      this.cookStepIndex = target;
      animateTo({ duration: 300, curve: Curve.EaseOut }, () => {
        this.stepMotion = true;
      });
      setTimeout(() => {
        this.switchingStep = false;
      }, 320);
    }, 160);
  }

  completeCookingStep(): void {
    const block = this.steps()[this.cookStepIndex];
    if (!AppStore.isStepDone(this.completed, this.recipe().id, block.id)) {
      AppStore.toggleStep(this.recipe().id, block.id);
    }
    if (this.cookStepIndex < this.steps().length - 1) {
      this.switchStep(1);
      return;
    }
    animateTo({ duration: 220, curve: Curve.EaseOut }, () => {
      this.stepMotion = false;
    });
    setTimeout(() => {
      this.cookFinished = true;
      animateTo({ duration: 460, curve: Curve.Friction }, () => {
        this.finishMotion = true;
      });
    }, 200);
  }

  finishCooking(): void {
    AppStore.markCooked(this.recipe().id);
    this.tab = 1;
    this.closeCooking();
  }

  @Builder
  topBar() {
    Row({ space: 10 }) {
      Stack() {
        Circle({ width: 48, height: 48 }).fill('#B3211F1A')
        AppIcon({ name: 'arrowLeft', iconSize: 25, color: '#FFFFFF' })
      }.onClick(() => this.navStack.pop())
      Blank()
      Pill({ text: Format.category(this.recipe().category).name, color: '#FFFFFF', filled: true, small: true })
        .backgroundColor('#80211F1A')
      FavoriteButton({ recipeId: this.recipe().id, light: true, iconSize: 23 })
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 8 })
    .position({ x: 0, y: 0 })
    .zIndex(5)
  }

  @Builder
  recipeHeader() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.recipe().coverFull && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe().coverFull}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .onError(() => { this.imageFailed = true; })
      } else {
        Column()
          .width('100%').height('100%')
          .linearGradient({ angle: 135, colors: [[Format.category(this.recipe().category).color, 0], ['#292D27', 1]] })
        Text(Format.category(this.recipe().category).mark)
          .fontSize(150).fontFamily('Cook Serif').fontColor('#1AFFFFFF')
          .position({ right: 18, top: 50 })
      }
      Column().width('100%').height('100%')
        .linearGradient({ angle: 180, colors: [['#4D171812', 0], ['#00000000', 0.3], ['#D9171812', 1]] })
      Column({ space: 10 }) {
        Text(this.recipe().name)
          .fontSize(32).lineHeight(40).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(Color.White).maxLines(2)
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(13), cross: LengthMetrics.vp(8) } }) {
          if (this.recipe().minutes > 0) {
            Row({ space: 4 }) {
              AppIcon({ name: 'clock', iconSize: 16, color: '#E6FFFFFF' })
              Text(this.recipe().duration).fontSize(11).fontColor('#D9FFFFFF').maxLines(1)
            }
          }
          Row({ space: 4 }) {
            AppIcon({ name: 'flame', iconSize: 16, color: '#E6FFFFFF' })
            Text(`难度 ${this.recipe().difficulty}/5`).fontSize(11).fontColor('#D9FFFFFF')
          }
          Row({ space: 4 }) {
            AppIcon({ name: 'users', iconSize: 16, color: '#E6FFFFFF' })
            Text(this.recipe().servings).fontSize(11).fontColor('#D9FFFFFF').maxLines(1)
          }
          if (this.recipe().calories > 0) {
            Row({ space: 4 }) {
              AppIcon({ name: 'flame', iconSize: 16, color: '#E6FFFFFF' })
              Text(`${this.recipe().calories} 千卡`).fontSize(11).fontColor('#D9FFFFFF').maxLines(1)
            }
          }
        }.width('100%')
      }
      .width('100%').constraintSize({ maxWidth: 880 })
      .alignItems(HorizontalAlign.Start).padding(20)
    }
    .width('100%').height(340)
  }

  @Builder
  stickyTabs() {
    Row({ space: 12 }) {
      this.tabItem('准备食材', 0)
      this.tabItem(`制作步骤 ${this.doneCount()}/${this.steps().length}`, 1)
      this.tabItem('小贴士', 2)
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .padding({ left: 22, right: 22, top: 8 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 9 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
        .maxLines(1)
      Stack() {
        Divider().strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent)
      }.width(28).height(3)
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => {
      animateTo({ duration: 220, curve: Curve.EaseInOut }, () => { this.tab = index; });
    })
  }

  @Builder
  ingredientPanel() {
    Column({ space: 18 }) {
      if (this.recipe().summary.length > 0) {
        Text(this.recipe().summary)
          .fontSize(14).lineHeight(25).fontColor(AppTheme.secondary(this.dark))
          .width('100%')
      }

      if (this.recipe().gallery.length > 1) {
        Column({ space: 10 }) {
          Text('成品与步骤预览').fontSize(17).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
          List({ space: 10 }) {
            ForEach(this.recipe().gallery.slice(1), (image: RecipeImage) => {
              ListItem() {
                Column() {
                  BlockImageView({ image: image, compact: true }).width(220)
                }
              }
            }, (image: RecipeImage) => image.src)
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(142)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      Row({ space: 12 }) {
        AppIcon({ name: 'users', iconSize: 24, color: AppTheme.primary })
        Column({ space: 3 }) {
          Text(`配方份量：${this.recipe().servings}`).fontSize(13).fontWeight(FontWeight.Medium)
            .fontColor(AppTheme.text(this.dark))
          Text('具体人数与用量以原文“计算”章节为准').fontSize(10).fontColor(AppTheme.muted(this.dark))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      }
      .width('100%').padding(15)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(18)

      Column({ space: 4 }) {
        Row() {
          Text('必备原料和工具').fontSize(19).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).layoutWeight(1)
          Text(`${this.recipe().ingredients.length} 项`).fontSize(11).fontColor(AppTheme.muted(this.dark))
        }.width('100%').margin({ bottom: 7 })
        ForEach(this.recipe().ingredients, (ingredient: string, index: number) => {
          Row({ space: 11 }) {
            Text(String(index + 1).padStart(2, '0'))
              .fontSize(10).fontColor(AppTheme.muted(this.dark)).width(22)
            Text(ingredient)
              .fontSize(14).lineHeight(22).fontColor(AppTheme.text(this.dark)).layoutWeight(1)
          }
          .width('100%')
          .padding({ top: 10, bottom: 10 })
          .border({ width: { bottom: 0.5 }, color: AppTheme.line(this.dark) })
        }, (ingredient: string, index: number) => `${index}-${ingredient}`)
      }.width('100%').alignItems(HorizontalAlign.Start)

      if (this.recipe().calculation.length > 0) {
        Column({ space: 4 }) {
          Text('用量与计算').fontSize(19).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).margin({ bottom: 8 })
          ForEach(this.recipe().calculation, (block: ContentBlock) => {
            ContentBlockView({
              block: block, recipeId: this.recipe().id, showStepActions: false,
              onRecipe: (id: number) => this.openRecipe(id),
              onArticle: (id: number) => this.openArticle(id)
            })
          }, (block: ContentBlock) => block.id)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      this.sourceAndLicense()
      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  stepsPanel() {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(this.doneCount() === this.steps().length ? '所有步骤都完成了，开饭吧。' : `已完成 ${this.doneCount()} / ${this.steps().length} 步`)
            .fontSize(13).fontColor(AppTheme.text(this.dark)).fontWeight(FontWeight.Medium)
          Progress({ value: this.progress() * 100, total: 100, type: ProgressType.Linear })
            .width('100%').height(5).color(AppTheme.sage).backgroundColor(AppTheme.soft(this.dark))
            .borderRadius(3)
        }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        if (this.doneCount() > 0) {
          Text('重置').fontSize(11).fontColor(AppTheme.muted(this.dark))
            .onClick(() => this.resetSteps())
        }
      }
      .width('100%').padding(15).backgroundColor(AppTheme.surface(this.dark)).borderRadius(16)
      .margin({ bottom: 10 })

      ForEach(this.recipe().blocks, (block: ContentBlock) => {
        ContentBlockView({
          block: block,
          recipeId: this.recipe().id,
          showStepActions: true,
          onRecipe: (id: number) => this.openRecipe(id),
          onArticle: (id: number) => this.openArticle(id),
          onTimer: (minutes: number, label: string) => this.openTimer(minutes, label)
        })
      }, (block: ContentBlock) => block.id)

      if (this.steps().length > 0 && this.doneCount() === this.steps().length) {
        Column({ space: 10 }) {
          AppIcon({ name: 'check', iconSize: 30, color: AppTheme.sage })
          Text('这道菜完成啦').fontSize(20).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
          Text('记录本次成果，下次可以在「做过」里找到。').fontSize(12).fontColor(AppTheme.secondary(this.dark))
          Button('完成这道菜', { type: ButtonType.Capsule })
            .height(42).backgroundColor(AppTheme.sage).fontSize(14)
            .onClick(() => {
              AppStore.markCooked(this.recipe().id);
              this.navStack.pop();
            })
        }
        .width('100%').padding(26).margin({ top: 18 })
        .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(20)
      }
      this.sourceAndLicense()
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  notesPanel() {
    Column({ space: 6 }) {
      if (this.recipe().notes.length === 0) {
        Text('这道菜没有额外提示，按步骤操作即可。')
          .fontSize(14).lineHeight(24).fontColor(AppTheme.secondary(this.dark))
      }
      ForEach(this.recipe().notes, (block: ContentBlock) => {
        ContentBlockView({
          block: block, recipeId: this.recipe().id, showStepActions: false,
          onRecipe: (id: number) => this.openRecipe(id),
          onArticle: (id: number) => this.openArticle(id)
        })
      }, (block: ContentBlock) => block.id)
      this.sourceAndLicense()
      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 22, right: 22, top: 18, bottom: 36 })
  }

  @Builder
  sourceAndLicense() {
    Column({ space: 8 }) {
      Divider().color(AppTheme.line(this.dark))
      Row({ space: 7 }) {
        AppIcon({ name: 'book', iconSize: 18, color: AppTheme.muted(this.dark) })
        Text('原文：HowToCook 开源社区').fontSize(11).fontColor(AppTheme.muted(this.dark)).layoutWeight(1)
        Row({ space: 3 }) {
          Text('查看原文').fontSize(11).fontColor(AppTheme.secondary(this.dark))
          AppIcon({ name: 'external', iconSize: 16, color: AppTheme.secondary(this.dark) })
        }.onClick(() => AppStore.openExternal(Format.sourceUrl(this.recipe().sourcePath)))
      }.width('100%')
      Text('菜谱内容遵循 Unlicense；操作时请注意用火、刀具、生食与食品安全。')
        .fontSize(10).lineHeight(17).fontColor(AppTheme.muted(this.dark))
    }.width('100%').margin({ top: 24 })
  }

  @Builder
  startCookingButton() {
    Row({ space: 10 }) {
      AppIcon({ name: 'pot', iconSize: 25, color: '#FFFFFF' })
      Text(this.doneCount() > 0 ? `继续做菜 · ${this.doneCount()}/${this.steps().length}` : '开始逐步做菜')
        .fontSize(16).fontWeight(FontWeight.Medium).fontColor(Color.White)
    }
    .justifyContent(FlexAlign.Center)
    .width('100%').height(56)
    .backgroundColor(AppTheme.primary)
    .borderRadius(18)
    .margin({ top: 22 })
    .scale({ x: this.startPressed ? 0.98 : 1, y: this.startPressed ? 0.98 : 1 })
    .shadow({ radius: 18, color: AppTheme.alpha(AppTheme.primary, 0.24), offsetY: 8 })
    .onTouch((event: TouchEvent) => {
      if (event.type === TouchType.Down) {
        animateTo({ duration: 120 }, () => { this.startPressed = true; });
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        animateTo({ duration: 180, curve: Curve.EaseOut }, () => { this.startPressed = false; });
      }
    })
    .onClick(() => this.openCooking())
  }

  @Builder
  cookingTopBar() {
    Row({ space: 12 }) {
      Column({ space: 3 }) {
        Text('专注做菜').fontSize(12).letterSpacing(1.8).fontColor('#99FFFFFF')
        Text(this.recipe().name).fontSize(15).fontColor('#F2EFE7').maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Stack() {
        Circle({ width: 46, height: 46 }).fill('#14FFFFFF')
        AppIcon({ name: 'close', iconSize: 24, color: '#FFFFFF' })
      }
      .onClick(() => this.closeCooking())
      .accessibilityText('退出专注做菜')
    }
    .width('100%').padding({ left: 22, right: 22, top: 18 })
  }

  @Builder
  cookingProgress() {
    Row({ space: 6 }) {
      ForEach(this.steps(), (block: ContentBlock, index: number) => {
        Row() {
        }
        .layoutWeight(1)
        .height(4)
        .borderRadius(2)
        .backgroundColor(index <= this.cookStepIndex ? '#D97652' : '#26FFFFFF')
        .animation({ duration: 280, curve: Curve.EaseOut })
      }, (block: ContentBlock) => `focus-progress-${block.id}`)
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 16 })
  }

  @Builder
  cookingFinish() {
    Column({ space: 16 }) {
      Stack() {
        Circle({ width: 148, height: 148 }).fill('#164F7468')
        Circle({ width: 112, height: 112 }).fill('#263F37')
        AppIcon({ name: 'check', iconSize: 54, color: '#A9CDBB' })
      }
      .scale({ x: this.finishMotion ? 1 : 0.55, y: this.finishMotion ? 1 : 0.55 })
      .opacity(this.finishMotion ? 1 : 0)

      Text('这道菜完成啦')
        .fontSize(30).lineHeight(38).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .opacity(this.finishMotion ? 1 : 0)
        .translate({ y: this.finishMotion ? 0 : 14 })
        .animation({ duration: 380, delay: 140, curve: Curve.EaseOut })

      Text('记录本次成果，下次可以在「收藏 · 做过」里找到。')
        .fontSize(13).lineHeight(21).fontColor('#A8B3A8').textAlign(TextAlign.Center)
        .constraintSize({ maxWidth: 300 })
        .opacity(this.finishMotion ? 1 : 0)
        .animation({ duration: 320, delay: 240, curve: Curve.EaseOut })

      Button('收好成果')
        .height(52).width(210).fontSize(16).margin({ top: 12 })
        .backgroundColor(AppTheme.sage).fontColor(Color.White)
        .opacity(this.finishMotion ? 1 : 0)
        .translate({ y: this.finishMotion ? 0 : 12 })
        .animation({ duration: 320, delay: 320, curve: Curve.EaseOut })
        .onClick(() => this.finishCooking())
    }
    .width('100%').layoutWeight(1).justifyContent(FlexAlign.Center)
    .padding({ left: 30, right: 30, bottom: 40 })
  }

  @Builder
  cookingMode() {
    Column() {
      this.cookingTopBar()

      if (this.steps().length > 0) {
        this.cookingProgress()

        if (this.cookFinished) {
          this.cookingFinish()
        } else {
          Row() {
            Text(`第 ${this.cookStepIndex + 1} 步`)
              .fontSize(14).fontWeight(FontWeight.Medium).fontColor('#E7B39B')
            Blank()
            Text(`${this.cookStepIndex + 1} / ${this.steps().length}`)
              .fontSize(13).fontColor('#8E9A90')
          }
          .width('100%').padding({ left: 26, right: 26, top: 22, bottom: 4 })

          Scroll() {
            Column({ space: 20 }) {
              Text(this.steps()[this.cookStepIndex].text)
                .fontSize(25).lineHeight(40).fontFamily('Cook Serif').fontColor(Color.White)
                .width('100%')
              ForEach(this.steps()[this.cookStepIndex].images, (image: RecipeImage) => {
                Image($rawfile(`images/${image.src}`)).width('100%').aspectRatio(1.35)
                  .objectFit(ImageFit.Cover).borderRadius(20)
              }, (image: RecipeImage) => image.src)
              Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(8) } }) {
                ForEach(Format.extractMinutes(this.steps()[this.cookStepIndex].text), (minutes: number) => {
                  Row({ space: 6 }) {
                    AppIcon({ name: 'timer', iconSize: 18, color: '#F3C7B2' })
                    Text(`计时 ${minutes} 分钟`)
                      .fontSize(13).fontColor('#F3C7B2')
                  }
                  .padding({ left: 14, right: 14, top: 9, bottom: 9 })
                  .backgroundColor('#12FFFFFF').borderRadius(18)
                  .onClick(() => this.openTimer(minutes, this.steps()[this.cookStepIndex].text))
                }, (minutes: number) => `focus-timer-${minutes}`)
              }.width('100%')
            }.width('100%').padding({ left: 26, right: 26, top: 12, bottom: 30 })
          }
          .layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
          .opacity(this.stepMotion ? 1 : 0)
          .translate({ y: this.stepMotion ? 0 : 18 })

          Row({ space: 12 }) {
            Button('上一步')
              .layoutWeight(1).height(52).fontSize(15)
              .backgroundColor('#12FFFFFF').fontColor(Color.White)
              .enabled(this.cookStepIndex > 0)
              .opacity(this.cookStepIndex > 0 ? 1 : 0.38)
              .onClick(() => this.switchStep(-1))
            Button(this.cookStepIndex === this.steps().length - 1 ? '完成本步' : '完成并继续')
              .layoutWeight(1.6).height(52).fontSize(15)
              .backgroundColor(AppTheme.primary).fontColor(Color.White)
              .onClick(() => this.completeCookingStep())
          }.width('100%').padding({ left: 22, right: 22, bottom: 28, top: 8 })
        }
      } else {
        Column({ space: 16 }) {
          AppIcon({ name: 'book', iconSize: 46, color: '#8E9A90' })
          Text('这道菜没有可逐步跟随的步骤').fontSize(17).fontColor(Color.White)
          Button('返回菜谱').height(46).backgroundColor('#12FFFFFF')
            .onClick(() => this.closeCooking())
        }.layoutWeight(1).justifyContent(FlexAlign.Center)
      }
    }
    .width('100%').height('100%').backgroundColor('#191C18')
    .opacity(this.cookMotion ? 1 : 0)
    .translate({ y: this.cookMotion ? 0 : 46 })
    .scale({ x: this.cookMotion ? 1 : 1.035, y: this.cookMotion ? 1 : 1.035 })
  }

  build() {
    Stack() {
      Column() {
        this.topBar()
        Scroll() {
          Column() {
            this.recipeHeader()
            this.stickyTabs()
            if (this.tab === 0) {
              this.ingredientPanel()
            } else if (this.tab === 1) {
              this.stepsPanel()
            } else {
              this.notesPanel()
            }
          }.width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%').height('100%')
      .opacity(this.contentEnter ? 1 : 0)
      .translate({ y: this.contentEnter ? 0 : 12 })

      if (this.showCookingMode) {
        this.cookingMode()
      }
    }
    .width('100%').height('100%')
    .backgroundColor(AppTheme.bg(this.dark))
    .onAppear(() => {
      animateTo({ duration: 380, curve: Curve.EaseOut }, () => { this.contentEnter = true; });
    })
  }

  resetSteps(): void {
    AppStore.clearRecipeSteps(this.recipe().id);
  }
}
