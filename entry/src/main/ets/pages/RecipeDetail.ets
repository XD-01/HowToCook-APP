import { ContentBlock, LinkInfo, Recipe, RecipeImage, RouteParam } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon, appIconSize, appIconBox } from '../components/AppIcon';
import { Pill } from '../components/Common';
import { ContentBlockView } from '../components/ContentBlocks';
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
  @StorageProp('favorites') favorites: number[] = [];
  @State favoritePop: boolean = false;
  @State tab: number = 0;

  @State showCookingMode: boolean = false;
  @State cookStepIndex: number = 0;
  @State imageFailed: boolean = false;
  @State failedImages: string[] = [];
  @State previewVisible: boolean = false;
  @State previewImageSrc: string = '';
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

  isFavorite(): boolean {
    return this.favorites.includes(this.recipe().id);
  }

  toggleFavorite(): void {
    animateTo({ duration: 150, curve: Curve.EaseOut }, () => { this.favoritePop = true; });
    AppStore.toggleFavorite(this.recipe().id);
    setTimeout(() => {
      animateTo({ duration: 240, curve: Curve.Friction }, () => { this.favoritePop = false; });
    }, 120);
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

  isImageFailed(src: string): boolean {
    return this.failedImages.includes(src);
  }

  markImageFailed(src: string): void {
    if (!this.isImageFailed(src)) {
      this.failedImages = this.failedImages.concat(src);
    }
  }

  openImagePreview(image: RecipeImage): void {
    this.previewImageSrc = image.src;
    this.previewVisible = true;
  }

  closeImagePreview(): void {
    this.previewVisible = false;
    this.previewImageSrc = '';
  }

  openLink(link: LinkInfo): void {
    if (link.recipeId > 0) {
      this.openRecipe(link.recipeId);
    } else if (link.articleId > 0) {
      this.openArticle(link.articleId);
    } else if (link.target.startsWith('https://') || link.target.startsWith('http://')) {
      AppStore.openExternal(link.target).catch(() => {});
    }
  }

  toggleStep(block: ContentBlock): void {
    animateTo({ duration: 240, curve: Curve.EaseOut }, () => {
      AppStore.toggleStep(this.recipe().id, block.id);
    });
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
    Flex({
      wrap: FlexWrap.Wrap,
      justifyContent: FlexAlign.SpaceBetween,
      alignItems: ItemAlign.Center,
      space: { main: LengthMetrics.vp(12), cross: LengthMetrics.vp(12) }
    }) {
      Stack() {
        Circle({ width: appIconBox(25), height: appIconBox(25) }).fill('#B3211F1A')
        AppIcon({ name: 'arrowLeft', iconSize: 25, color: '#FFFFFF' })
      }
      .width(appIconBox(25))
      .height(appIconBox(25))
      .onClick(() => this.navStack.pop())
      .accessibilityText('返回')

      Stack() {
        Circle({ width: appIconBox(23), height: appIconBox(23) }).fill('#521B1D18')
        AppIcon({
          name: 'heart',
          iconSize: 23,
          color: this.isFavorite() ? AppTheme.primary : '#FFFFFF',
          filled: this.isFavorite()
        })
        .scale({ x: this.favoritePop ? 1.24 : 1, y: this.favoritePop ? 1.24 : 1 })
        .animation({ duration: 220, curve: Curve.EaseOut })
      }
      .width(appIconBox(23))
      .height(appIconBox(23))
      .onClick(() => this.toggleFavorite())
      .accessibilityText(this.isFavorite() ? '取消收藏' : '收藏菜谱')
    }
    .width('100%')
    .padding({ top: 12, bottom: 8 })
  }

  @Builder
  recipeMetaItem(iconName: string, text: string) {
    Column({ space: 10 }) {
      AppIcon({ name: iconName, iconSize: 16, color: '#E6FFFFFF' })
      Text(text).fontSize(13).lineHeight(20).fontColor('#D9FFFFFF')
        .textAlign(TextAlign.Center).width('100%')
    }
    .width(appIconSize(16))
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  recipeHeader() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.recipe().coverFull && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe().coverFull}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .position({ x: 0, y: 0 })
          .onError(() => { this.imageFailed = true; })
      } else {
        Column()
          .width('100%').height('100%')
          .position({ x: 0, y: 0 })
          .linearGradient({ angle: 135, colors: [[Format.category(this.recipe().category).color, 0], ['#292D27', 1]] })
        Text(Format.category(this.recipe().category).mark)
          .fontSize(150).fontFamily('Cook Serif').fontColor('#1AFFFFFF')
          .position({ right: 18, top: 50 })
      }
      Column().width('100%').height('100%')
        .position({ x: 0, y: 0 })
        .linearGradient({ angle: 180, colors: [['#4D171812', 0], ['#00000000', 0.3], ['#D9171812', 1]] })
      Column({ space: 16 }) {
        this.topBar()
        Column({ space: 12 }) {
          Pill({ text: Format.category(this.recipe().category).name, color: '#FFFFFF', filled: true, small: true })
            .backgroundColor('#80211F1A')
          Text(this.recipe().name)
            .fontSize(32).lineHeight(40).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
          Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(13), cross: LengthMetrics.vp(12) } }) {
            if (this.recipe().minutes > 0) {
              this.recipeMetaItem('clock', this.recipe().duration)
            }
            this.recipeMetaItem('flame', `难度 ${this.recipe().difficulty}/5`)
            this.recipeMetaItem('users', this.recipe().servings)
            if (this.recipe().calories > 0) {
              this.recipeMetaItem('flame', `${this.recipe().calories} 千卡`)
            }
          }.width('100%')
        }.width('100%').alignItems(HorizontalAlign.Start)
      }
      .width('100%').constraintSize({ maxWidth: 880 })
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, bottom: 20 })
    }
    .width('100%').constraintSize({ minHeight: 340 })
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
    .padding({ left: 16, right: 16, top: 8 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 9 }) {
      Text(title)
        .fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
        .maxLines(2).textAlign(TextAlign.Center).lineHeight(20)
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
  contentImage(image: RecipeImage, compact: boolean) {
    Column({ space: 7 }) {
      if (!this.isImageFailed(compact ? image.thumb : image.src)) {
        Image($rawfile(`images/${compact ? image.thumb : image.src}`))
          .width('100%')
          .aspectRatio(compact ? 1.7 : 1.45)
          .objectFit(ImageFit.Cover)
          .borderRadius(14)
          .backgroundColor(AppTheme.soft(this.dark))
          .onError(() => this.markImageFailed(compact ? image.thumb : image.src))
          .onClick(() => this.openImagePreview(image))
      }
      if (image.caption.length > 0 && !compact) {
        Text(image.caption).fontSize(11).lineHeight(17).fontColor(AppTheme.muted(this.dark))
      }
    }.width('100%')
  }

  @Builder
  imagePreview() {
    Stack() {
      Column()
        .width('100%').height('100%')
        .backgroundColor('#F211130F')
        .onClick(() => this.closeImagePreview())
      if (this.previewImageSrc.length > 0) {
        Image($rawfile(`images/${this.previewImageSrc}`))
          .width('94%').objectFit(ImageFit.Contain).borderRadius(12)
      }
      Stack() {
        Circle({ width: appIconBox(26), height: appIconBox(26) }).fill('#33FFFFFF')
        AppIcon({ name: 'close', iconSize: 26, color: '#FFFFFF' })
      }
      .width(appIconBox(26)).height(appIconBox(26))
      .position({ top: 18, right: 16 })
      .onClick(() => this.closeImagePreview())
      .accessibilityText('关闭图片预览')
    }
    .width('100%').height('100%').zIndex(10)
  }

  @Builder
  contentLinkChips(block: ContentBlock) {
    if (block.links.length > 0) {
      Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(10) } }) {
        ForEach(block.links, (link: LinkInfo, index: number) => {
          Column({ space: 8 }) {
            Text(link.label).fontSize(13).lineHeight(20).fontColor(AppTheme.primary)
              .textAlign(TextAlign.Center).constraintSize({ maxWidth: '100%' })
            AppIcon({ name: 'arrowRight', iconSize: 14, color: AppTheme.primary })
          }
          .alignItems(HorizontalAlign.Center)
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(AppTheme.primarySoft(this.dark)).borderRadius(18)
          .onClick(() => this.openLink(link))
        }, (link: LinkInfo, index: number) => `${link.target}-${index}`)
      }
      .width('100%')
      .margin({ top: 7 })
    }
  }

  @Builder
  stepTimerChips(block: ContentBlock) {
    Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(10) } }) {
      ForEach(Format.extractMinutes(block.text), (minutes: number) => {
        Column({ space: 8 }) {
          AppIcon({ name: 'timer', iconSize: 16, color: AppTheme.sage })
          Text(`定时 ${minutes} 分钟`).fontSize(13).lineHeight(20).fontColor(AppTheme.sage)
            .textAlign(TextAlign.Center)
        }
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(20)
        .onClick(() => this.openTimer(minutes, block.text))
      }, (minutes: number) => `${block.id}-timer-${minutes}`)
    }
    .width('100%')
    .margin({ top: 9 })
  }

  @Builder
  blockImages(block: ContentBlock) {
    if (block.images.length > 0) {
      Column({ space: 9 }) {
        ForEach(block.images, (image: RecipeImage) => {
          this.contentImage(image, false)
        }, (image: RecipeImage) => image.src)
      }.width('100%').margin({ top: 10 })
    }
  }

  @Builder
  recipeStep(block: ContentBlock, showTimer: boolean) {
    Column({ space: 14 }) {
      Stack() {
        Circle({ width: appIconBox(22, 16), height: appIconBox(22, 16) })
          .fill(AppStore.isStepDone(this.completed, this.recipe().id, block.id) ?
            AppTheme.sage : AppTheme.primarySoft(this.dark))
        if (AppStore.isStepDone(this.completed, this.recipe().id, block.id)) {
          AppIcon({ name: 'check', iconSize: 22, color: '#FFFFFF' })
        } else {
          Text(String(block.number)).fontSize(20).fontWeight(FontWeight.Medium).fontColor(AppTheme.primary)
        }
      }
      .width(appIconBox(22, 16))
      .height(appIconBox(22, 16))
      .onClick(() => this.toggleStep(block))
      .accessibilityText(AppStore.isStepDone(this.completed, this.recipe().id, block.id) ? '标记步骤未完成' : '标记步骤完成')

      Column({ space: 6 }) {
        Text(block.text)
          .fontSize(15)
          .lineHeight(25)
          .fontColor(AppStore.isStepDone(this.completed, this.recipe().id, block.id) ?
            AppTheme.muted(this.dark) : AppTheme.text(this.dark))
          .decoration({
            type: AppStore.isStepDone(this.completed, this.recipe().id, block.id) ?
              TextDecorationType.LineThrough : TextDecorationType.None,
            color: AppTheme.muted(this.dark)
          })
          .width('100%')
        if (showTimer) {
          this.stepTimerChips(block)
        }
        this.contentLinkChips(block)
        this.blockImages(block)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ top: 12, bottom: 12 })
    .opacity(AppStore.isStepDone(this.completed, this.recipe().id, block.id) ? 0.72 : 1)
  }

  @Builder
  recipeTextBlock(block: ContentBlock) {
    Column({ space: 4 }) {
      if (block.kind === 'bullet' || block.kind === 'ordered') {
        Row({ space: 10 }) {
          if (block.kind === 'bullet') {
            Circle({ width: 5, height: 5 }).fill(AppTheme.primary).margin({ top: 10 })
          } else {
            Text(`${block.number}.`).fontSize(13).lineHeight(23).fontColor(AppTheme.primary).width(24)
          }
          Text(block.text)
            .fontSize(14).lineHeight(23).fontColor(AppTheme.secondary(this.dark)).layoutWeight(1)
        }
        .width('100%').alignItems(VerticalAlign.Top)
      } else {
        Text(block.text)
          .fontSize(14)
          .lineHeight(24)
          .fontColor(block.kind === 'quote' ? AppTheme.sage : AppTheme.secondary(this.dark))
          .width('100%')
          .padding(block.kind === 'quote' ? 13 : 0)
          .backgroundColor(block.kind === 'quote' ?
            (this.dark ? '#26332E' : '#E7EEE8') : Color.Transparent)
          .borderRadius(12)
      }
      this.contentLinkChips(block)
      this.blockImages(block)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({
      left: block.kind === 'bullet' || block.kind === 'ordered' ? block.level * 18 : 0,
      top: 5,
      bottom: 5
    })
  }

  @Builder
  recipeContentBlock(block: ContentBlock, showStepActions: boolean) {
    if (block.kind === 'step') {
      this.recipeStep(block, showStepActions)
    } else if (block.kind === 'heading' || block.kind === 'table') {
      ContentBlockView({
        block: block,
        recipeId: this.recipe().id,
        showStepActions: showStepActions,
        onRecipe: (id: number) => this.openRecipe(id),
        onArticle: (id: number) => this.openArticle(id),
        onTimer: (minutes: number, label: string) => this.openTimer(minutes, label)
      })
    } else {
      this.recipeTextBlock(block)
    }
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
                  this.contentImage(image, true)
                }.width(220)
              }
            }, (image: RecipeImage) => image.src)
          }
          .listDirection(Axis.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
          .height(142)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      Column({ space: 12 }) {
        AppIcon({ name: 'users', iconSize: 24, color: AppTheme.primary })
        Text(`配方份量：${this.recipe().servings}`).fontSize(15).lineHeight(24).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).width('100%')
      }
      .width('100%').alignItems(HorizontalAlign.Start).padding(15)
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
            this.recipeContentBlock(block, false)
          }, (block: ContentBlock) => block.id)
        }.width('100%').alignItems(HorizontalAlign.Start)
      }

      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 18, bottom: 36 })
  }

  @Builder
  stepsPanel() {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(`${this.doneCount()} / ${this.steps().length}`)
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
        this.recipeContentBlock(block, true)
      }, (block: ContentBlock) => block.id)

      if (this.steps().length > 0 && this.doneCount() === this.steps().length) {
        Column({ space: 10 }) {
          AppIcon({ name: 'check', iconSize: 30, color: AppTheme.sage })
          Text('这道菜完成啦').fontSize(20).lineHeight(28).fontFamily('Cook Serif')
            .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).textAlign(TextAlign.Center)
          Button('完成这道菜', { type: ButtonType.Capsule })
            .constraintSize({ minHeight: 48 })
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            .backgroundColor(AppTheme.sage).fontSize(14)
            .onClick(() => {
              AppStore.markCooked(this.recipe().id);
              this.navStack.pop();
            })
        }
        .width('100%').padding(26).margin({ top: 18 })
        .backgroundColor(this.dark ? '#26332E' : '#E7EEE8').borderRadius(20)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 18, bottom: 36 })
  }

  @Builder
  notesPanel() {
    Column({ space: 6 }) {
      if (this.recipe().notes.length === 0) {
        Text('暂无提示')
          .fontSize(14).lineHeight(24).fontColor(AppTheme.secondary(this.dark))
      }
      ForEach(this.recipe().notes, (block: ContentBlock) => {
        this.recipeContentBlock(block, false)
      }, (block: ContentBlock) => block.id)
      this.startCookingButton()
    }
    .width('100%')
    .constraintSize({ maxWidth: 880 })
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 18, bottom: 36 })
  }

  @Builder
  startCookingButton() {
    Flex({
      wrap: FlexWrap.Wrap,
      justifyContent: FlexAlign.Center,
      alignItems: ItemAlign.Center,
      space: { main: LengthMetrics.vp(16), cross: LengthMetrics.vp(12) }
    }) {
      AppIcon({ name: 'pot', iconSize: 25, color: '#FFFFFF' })
      Text(this.doneCount() > 0 ? `继续做菜 · ${this.doneCount()}/${this.steps().length}` : '开始逐步做菜')
        .fontSize(16).lineHeight(24).fontWeight(FontWeight.Medium).fontColor(Color.White)
        .textAlign(TextAlign.Center)
        .constraintSize({ maxWidth: '100%' })
    }
    .width('100%')
    .constraintSize({ minHeight: appIconBox(25) })
    .padding({ left: 20, right: 20, top: 16, bottom: 16 })
    .backgroundColor(AppTheme.primary)
    .borderRadius(24)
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
    Column({ space: 14 }) {
      Row() {
        Blank()
        Stack() {
          Circle({ width: appIconBox(24), height: appIconBox(24) }).fill('#14FFFFFF')
          AppIcon({ name: 'close', iconSize: 24, color: '#FFFFFF' })
        }
        .width(appIconBox(24))
        .height(appIconBox(24))
        .onClick(() => this.closeCooking())
        .accessibilityText('退出专注做菜')
      }.width('100%')

      Column({ space: 6 }) {
        Text(this.recipe().name).fontSize(18).lineHeight(26).fontColor('#F2EFE7')
          .width('100%')
      }.alignItems(HorizontalAlign.Start).width('100%')
    }
    .width('100%').padding({ left: 16, right: 16, top: 18 })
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
    Scroll() {
      Column({ space: 20 }) {
        AppIcon({ name: 'check', iconSize: 54, color: '#A9CDBB' })
          .scale({ x: this.finishMotion ? 1 : 0.55, y: this.finishMotion ? 1 : 0.55 })
          .opacity(this.finishMotion ? 1 : 0)

        Text('这道菜完成啦')
          .fontSize(30).lineHeight(40).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
          .fontColor(Color.White).textAlign(TextAlign.Center).width('100%')
          .opacity(this.finishMotion ? 1 : 0)
          .translate({ y: this.finishMotion ? 0 : 14 })
          .animation({ duration: 380, delay: 140, curve: Curve.EaseOut })

        Button('收好成果')
          .width('100%').constraintSize({ maxWidth: 320, minHeight: 56 })
          .fontSize(16).padding({ left: 24, right: 24, top: 14, bottom: 14 })
          .backgroundColor(AppTheme.sage).fontColor(Color.White)
          .opacity(this.finishMotion ? 1 : 0)
          .translate({ y: this.finishMotion ? 0 : 12 })
          .animation({ duration: 320, delay: 320, curve: Curve.EaseOut })
          .onClick(() => this.finishCooking())
      }
      .width('100%').constraintSize({ maxWidth: 600 })
      .alignItems(HorizontalAlign.Center)
      .padding({ left: 24, right: 24, top: 24, bottom: 40 })
    }
    .layoutWeight(1).width('100%').scrollBar(BarState.Off).align(Alignment.Top)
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
          .width('100%').padding({ left: 16, right: 16, top: 22, bottom: 4 })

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
                  Column({ space: 10 }) {
                    AppIcon({ name: 'timer', iconSize: 18, color: '#F3C7B2' })
                    Text(`计时 ${minutes} 分钟`)
                      .fontSize(14).lineHeight(22).fontColor('#F3C7B2').textAlign(TextAlign.Center)
                      .constraintSize({ maxWidth: '100%' })
                  }
                  .alignItems(HorizontalAlign.Center)
                  .padding({ left: 16, right: 16, top: 12, bottom: 12 })
                  .backgroundColor('#12FFFFFF').borderRadius(24)
                  .onClick(() => this.openTimer(minutes, this.steps()[this.cookStepIndex].text))
                }, (minutes: number) => `focus-timer-${minutes}`)
              }.width('100%')
            }.width('100%').padding({ left: 16, right: 16, top: 12, bottom: 30 })
          }
          .layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
          .opacity(this.stepMotion ? 1 : 0)
          .translate({ y: this.stepMotion ? 0 : 18 })

          Column({ space: 12 }) {
            Button('上一步')
              .width('100%').constraintSize({ minHeight: 52 })
              .fontSize(15).padding({ left: 20, right: 20, top: 13, bottom: 13 })
              .backgroundColor('#12FFFFFF').fontColor(Color.White)
              .enabled(this.cookStepIndex > 0)
              .opacity(this.cookStepIndex > 0 ? 1 : 0.38)
              .onClick(() => this.switchStep(-1))
            Button(this.cookStepIndex === this.steps().length - 1 ? '完成本步' : '完成并继续')
              .width('100%').constraintSize({ minHeight: 52 })
              .fontSize(15).padding({ left: 20, right: 20, top: 13, bottom: 13 })
              .backgroundColor(AppTheme.primary).fontColor(Color.White)
              .onClick(() => this.completeCookingStep())
          }.width('100%').padding({ left: 16, right: 16, bottom: 28, top: 12 })
        }
      } else {
        Scroll() {
          Column({ space: 20 }) {
            AppIcon({ name: 'book', iconSize: 46, color: '#8E9A90' })
            Text('暂无步骤').fontSize(17).lineHeight(26).fontColor(Color.White)
              .textAlign(TextAlign.Center).width('100%')
            Button('返回菜谱').constraintSize({ minHeight: 48 })
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .backgroundColor('#12FFFFFF')
              .onClick(() => this.closeCooking())
          }
          .width('100%').padding({ left: 24, right: 24, top: 24, bottom: 36 })
        }
        .layoutWeight(1).width('100%').scrollBar(BarState.Off).align(Alignment.Top)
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

      if (this.previewVisible) {
        this.imagePreview()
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
