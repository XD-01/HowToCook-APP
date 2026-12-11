import { ContentBlock, LinkInfo, RecipeImage, RouteParam, TipArticle } from '../models/Models';
import { Format } from '../utils/Format';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon, appIconBox } from '../components/AppIcon';
import { LengthMetrics } from '@kit.ArkUI';

export interface ArticleParam extends RouteParam {
  id: number;
}

@Component
export struct ArticleDetailPage {
  @Consume('navStack') navStack: NavPathStack;
  @Prop param: ArticleParam = { id: 0 };
  @StorageProp('darkMode') dark: boolean = false;
  @StorageProp('completedSteps') completed: string[] = [];
  @State failed: boolean = false;
  @State enter: boolean = false;
  @State failedImages: string[] = [];
  @State previewVisible: boolean = false;
  @State previewSrc: string = '';

  article(): TipArticle {
    return Format.article(this.param.id);
  }

  openRecipe(id: number): void {
    AppNavigator.recipe(this.navStack, id);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  stepDone(block: ContentBlock): boolean {
    return AppStore.isStepDone(this.completed, 0, block.id);
  }

  imageFailed(src: string): boolean {
    return this.failedImages.includes(src);
  }

  markImageFailed(src: string): void {
    if (!this.failedImages.includes(src)) {
      this.failedImages = [...this.failedImages, src];
    }
  }

  openLink(link: LinkInfo): void {
    if (link.recipeId > 0) {
      this.openRecipe(link.recipeId);
    } else if (link.articleId > 0) {
      this.openArticle(link.articleId);
    } else if (/^https:\/\//.test(link.target) || /^http:\/\//.test(link.target)) {
      AppStore.openExternal(link.target).catch(() => {});
    }
  }

  @Builder
  linkChips(block: ContentBlock) {
    if (block.links.length > 0) {
      Flex({
        wrap: FlexWrap.Wrap,
        space: { main: LengthMetrics.vp(10), cross: LengthMetrics.vp(10) }
      }) {
        ForEach(block.links, (link: LinkInfo, index: number) => {
          Column({ space: 8 }) {
            AppIcon({ name: 'arrowRight', iconSize: 14, color: AppTheme.primary })
            Text(link.label).fontSize(13).lineHeight(20).fontColor(AppTheme.primary)
              .textAlign(TextAlign.Center).constraintSize({ maxWidth: '100%' })
          }
          .constraintSize({ minHeight: appIconBox(14, 8) })
          .padding({ left: 14, right: 14, top: 10, bottom: 10 })
          .backgroundColor(AppTheme.primarySoft(this.dark))
          .borderRadius(20)
          .alignItems(HorizontalAlign.Center)
          .onClick(() => this.openLink(link))
        }, (link: LinkInfo, index: number) => `${link.target}-${index}`)
      }
      .width('100%')
      .margin({ top: 10 })
    }
  }

  @Builder
  blockImages(block: ContentBlock) {
    if (block.images.length > 0) {
      Column({ space: 12 }) {
        ForEach(block.images, (image: RecipeImage) => {
          Column({ space: 8 }) {
            if (!this.imageFailed(image.src)) {
              Image($rawfile(`images/${image.src}`))
                .width('100%')
                .aspectRatio(1.45)
                .objectFit(ImageFit.Cover)
                .borderRadius(14)
                .backgroundColor(AppTheme.soft(this.dark))
                .onError(() => this.markImageFailed(image.src))
                .onClick(() => {
                  this.previewSrc = image.src;
                  this.previewVisible = true;
                })
            }
            if (image.caption.length > 0) {
              Text(image.caption).fontSize(12).lineHeight(20).fontColor(AppTheme.muted(this.dark))
                .width('100%')
            }
          }.width('100%').alignItems(HorizontalAlign.Start)
        }, (image: RecipeImage) => image.src)
      }.width('100%').margin({ top: 10 })
    }
  }

  @Builder
  tableView(block: ContentBlock) {
    Scroll() {
      Column() {
        ForEach(block.rows, (row: string[], rowIndex: number) => {
          Row() {
            ForEach(row, (cell: string, cellIndex: number) => {
              Text(cell)
                .fontSize(13)
                .lineHeight(21)
                .fontWeight(rowIndex === 0 ? FontWeight.Medium : FontWeight.Normal)
                .fontColor(rowIndex === 0 ? AppTheme.text(this.dark) : AppTheme.secondary(this.dark))
                .padding(10)
                .width(160)
            }, (cell: string, cellIndex: number) => `${rowIndex}-cell-${cellIndex}-${cell}`)
          }
          .backgroundColor(rowIndex === 0 ? AppTheme.soft(this.dark) : Color.Transparent)
          .width('100%')
        }, (row: string[], rowIndex: number) => `row-${rowIndex}`)
      }
      .alignItems(HorizontalAlign.Start)
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Auto)
    .width('100%')
    .borderRadius(14)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .margin({ bottom: 8 })
  }

  @Builder
  stepBlock(block: ContentBlock) {
    Column({ space: 14 }) {
      Stack() {
        Circle({ width: appIconBox(22, 16), height: appIconBox(22, 16) })
          .fill(this.stepDone(block) ? AppTheme.sage : AppTheme.primarySoft(this.dark))
        if (this.stepDone(block)) {
          AppIcon({ name: 'check', iconSize: 22, color: '#FFFFFF' })
        } else {
          Text(String(block.number)).fontSize(20).lineHeight(28)
            .fontWeight(FontWeight.Medium).fontColor(AppTheme.primary)
        }
      }
      .width(appIconBox(22, 16))
      .height(appIconBox(22, 16))
      .onClick(() => {
        animateTo({ duration: 240, curve: Curve.EaseOut }, () => {
          AppStore.toggleStep(0, block.id);
        });
      })
      .accessibilityText(this.stepDone(block) ? '标记步骤未完成' : '标记步骤完成')

      Column({ space: 8 }) {
        Text(block.text)
          .fontSize(16).lineHeight(27)
          .fontColor(this.stepDone(block) ? AppTheme.muted(this.dark) : AppTheme.text(this.dark))
          .decoration({
            type: this.stepDone(block) ? TextDecorationType.LineThrough : TextDecorationType.None,
            color: AppTheme.muted(this.dark)
          })
          .width('100%')
        this.linkChips(block)
        this.blockImages(block)
      }
      .width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ top: 14, bottom: 14 })
    .opacity(this.stepDone(block) ? 0.72 : 1)
  }

  @Builder
  textBlock(block: ContentBlock) {
    Column({ space: 6 }) {
      if (block.kind === 'bullet' || block.kind === 'ordered') {
        Row({ space: 10 }) {
          if (block.kind === 'bullet') {
            Circle({ width: 5, height: 5 }).fill(AppTheme.primary).margin({ top: 11 })
          } else {
            Text(`${block.number}.`).fontSize(14).lineHeight(24)
              .fontColor(AppTheme.primary).constraintSize({ minWidth: 26 })
          }
          Text(block.text)
            .fontSize(15).lineHeight(25).fontColor(AppTheme.secondary(this.dark))
            .layoutWeight(1)
        }
        .width('100%').alignItems(VerticalAlign.Top)
      } else {
        Text(block.text)
          .fontSize(15).lineHeight(25)
          .fontColor(block.kind === 'quote' ? AppTheme.sage : AppTheme.secondary(this.dark))
          .width('100%')
          .padding(block.kind === 'quote' ? 14 : 0)
          .backgroundColor(block.kind === 'quote' ?
            (this.dark ? '#26332E' : '#E7EEE8') : Color.Transparent)
          .borderRadius(12)
      }
      this.linkChips(block)
      this.blockImages(block)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({
      left: block.kind === 'bullet' || block.kind === 'ordered' ? block.level * 18 : 0,
      top: 6,
      bottom: 6
    })
  }

  @Builder
  contentBlock(block: ContentBlock) {
    if (block.kind === 'heading') {
      Text(block.text)
        .fontSize(block.level >= 2 ? 21 : 18)
        .lineHeight(30)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
        .width('100%')
        .margin({ top: 16, bottom: 5 })
    } else if (block.kind === 'table') {
      this.tableView(block)
    } else if (block.kind === 'step') {
      this.stepBlock(block)
    } else {
      this.textBlock(block)
    }
  }

  @Builder
  imagePreview() {
    Column() {
      Row() {
        Blank()
        Stack() {
          Circle({ width: appIconBox(26), height: appIconBox(26) }).fill('#33FFFFFF')
          AppIcon({ name: 'close', iconSize: 26, color: '#FFFFFF' })
        }
        .width(appIconBox(26))
        .height(appIconBox(26))
        .onClick(() => { this.previewVisible = false; })
        .accessibilityText('关闭图片预览')
      }
      .width('100%')
      .padding({ top: 18, right: 16 })

      if (this.previewSrc.length > 0) {
        Image($rawfile(`images/${this.previewSrc}`))
          .width('94%')
          .layoutWeight(1)
          .objectFit(ImageFit.Contain)
          .borderRadius(12)
          .margin({ top: 12, bottom: 24 })
      }
    }
    .width('100%').height('100%')
    .backgroundColor('#F211130F')
  }

  build() {
    Column() {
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
      }.width('100%').padding({ left: 12, right: 12, top: 12, bottom: 8 })

      Scroll() {
        Column({ space: 12 }) {
          Column({ space: 10 }) {
            Text(this.article().category).fontSize(11).lineHeight(18).letterSpacing(2).fontColor(AppTheme.sage)
            Text(this.article().title)
              .fontSize(34).lineHeight(43).fontFamily('Cook Serif').fontWeight(FontWeight.Bold)
              .fontColor(AppTheme.text(this.dark)).width('100%')
          }.width('100%').alignItems(HorizontalAlign.Start).padding({ left: 22, right: 22, top: 16, bottom: 10 })

          if (this.article().cover && !this.failed) {
            Image($rawfile(`images/${this.article().cover}`))
              .width('100%').height(230).objectFit(ImageFit.Cover)
              .onError(() => { this.failed = true; })
              .borderRadius(20)
              .padding({ left: 20, right: 20 })
          }

          Column({ space: 4 }) {
            ForEach(this.article().blocks, (block: ContentBlock) => {
              this.contentBlock(block)
            }, (block: ContentBlock) => block.id)
          }
          .width('100%').alignItems(HorizontalAlign.Start)
          .padding({ left: 22, right: 22, top: 8, bottom: 36 })
        }
        .width('100%')
        .constraintSize({ maxWidth: 880 })
      }
      .layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
    }
    .width('100%').height('100%').backgroundColor(AppTheme.bg(this.dark))
    .opacity(this.enter ? 1 : 0)
    .translate({ y: this.enter ? 0 : 12 })
    .onAppear(() => {
      animateTo({ duration: 360, curve: Curve.EaseOut }, () => { this.enter = true; });
    })
    .bindContentCover(this.previewVisible, this.imagePreview(), {
      modalTransition: ModalTransition.ALPHA,
      backgroundColor: Color.Transparent,
      onDisappear: () => { this.previewVisible = false; }
    })
  }
}
