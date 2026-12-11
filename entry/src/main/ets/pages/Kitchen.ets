import { ARTICLES } from '../data/GeneratedContent';
import { TipArticle } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppNavigator } from '../utils/AppNavigator';
import { AppIcon } from '../components/AppIcon';
import { PageHeader, SectionTitle } from '../components/Common';
import { LengthMetrics } from '@kit.ArkUI';

@Component
export struct KitchenPage {
  @Consume('navStack') navStack: NavPathStack;
  @StorageProp('darkMode') dark: boolean = false;
  @State tab: number = 0;
  @State ingredientIndex: number = 0;
  @State milliliters: number = 200;

  private readonly names: string[] = ['清水 / 牛奶', '食用油', '普通面粉', '大米'];
  private readonly densities: number[] = [1.0, 0.92, 0.53, 0.85];

  grams(): number {
    return Math.round(this.milliliters * this.densities[this.ingredientIndex]);
  }

  openArticle(id: number): void {
    AppNavigator.article(this.navStack, id);
  }

  @Builder
  guideList() {
    Column({ space: 24 }) {
      Text('把基本功练扎实').fontSize(22).lineHeight(30).fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).width('100%')
      GridRow({ columns: 12, gutter: { x: 16, y: 22 } }) {
        ForEach(['厨房准备', '基础课堂', '进阶技巧'], (group: string) => {
          GridCol({ span: { xs: 12, md: 6, lg: 4 } }) {
            Column({ space: 12 }) {
              SectionTitle({ title: group })
              ForEach(ARTICLES.filter((article: TipArticle) => article.category === group), (article: TipArticle) => {
                Column({ space: 12 }) {
                  Stack() {
                    if (article.cover) {
                      Image($rawfile(`images/${article.cover}`))
                        .width('100%').height('100%').objectFit(ImageFit.Cover)
                    } else {
                      Text(article.mark).fontSize(24).fontFamily('Cook Serif').fontColor(AppTheme.sage)
                    }
                  }
                  .width('100%').height(150).borderRadius(16).clip(true)
                  .backgroundColor(AppTheme.soft(this.dark))

                  Column({ space: 10 }) {
                    Text(article.title).fontSize(17).lineHeight(25).fontWeight(FontWeight.Medium)
                      .fontColor(AppTheme.text(this.dark)).width('100%')
                    AppIcon({ name: 'arrowRight', iconSize: 20, color: AppTheme.muted(this.dark) })
                  }
                  .width('100%').alignItems(HorizontalAlign.Start)
                }
                .width('100%').padding(12)
                .backgroundColor(AppTheme.surface(this.dark)).borderRadius(16)
                .onClick(() => this.openArticle(article.id))
                .accessibilityText(`阅读${article.title}`)
              }, (article: TipArticle) => `${article.id}`)
            }.width('100%').alignItems(HorizontalAlign.Start)
          }
        }, (group: string) => group)
      }.width('100%')
    }.width('100%')
  }

  @Builder
  converter() {
    Column({ space: 20 }) {
      Text('毫升 ↔ 克').fontSize(24).lineHeight(32).fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark)).width('100%')

      Column({ space: 18 }) {
        Text('选择食材').fontSize(12).fontColor(AppTheme.secondary(this.dark)).width('100%')
        Flex({ wrap: FlexWrap.Wrap, space: { main: LengthMetrics.vp(8), cross: LengthMetrics.vp(9) } }) {
          ForEach(this.names, (name: string, index: number) => {
            Text(name)
              .fontSize(12)
              .fontColor(this.ingredientIndex === index ? Color.White : AppTheme.secondary(this.dark))
              .padding({ left: 13, right: 13, top: 9, bottom: 9 })
              .backgroundColor(this.ingredientIndex === index ? AppTheme.primary : AppTheme.soft(this.dark))
              .borderRadius(18)
              .onClick(() => { this.ingredientIndex = index; })
          }, (name: string) => name)
        }.width('100%')

        Column({ space: 12 }) {
          Column({ space: 8 }) {
            Text(`${this.milliliters}`).fontSize(38).lineHeight(48).fontFamily('Cook Serif')
              .fontWeight(FontWeight.Bold).fontColor(AppTheme.text(this.dark))
            Text('毫升 ml').fontSize(13).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
          }.width('100%').alignItems(HorizontalAlign.Center)
          AppIcon({ name: 'arrowRight', iconSize: 22, color: AppTheme.muted(this.dark) })
            .rotate({ angle: 90 })
          Column({ space: 8 }) {
            Text(`${this.grams()}`).fontSize(38).lineHeight(48).fontFamily('Cook Serif')
              .fontWeight(FontWeight.Bold).fontColor(AppTheme.primary)
            Text('克 g（约）').fontSize(13).lineHeight(20).fontColor(AppTheme.secondary(this.dark))
          }.width('100%').alignItems(HorizontalAlign.Center)
        }.width('100%').padding({ top: 12, bottom: 12 })

        Slider({ value: this.milliliters, min: 10, max: 1000, step: 10 })
          .selectedColor(AppTheme.primary)
          .trackColor(AppTheme.soft(this.dark))
          .blockColor(AppTheme.surface(this.dark))
          .onChange((value: number) => { this.milliliters = Math.round(value); })
        Row() {
          Text('10 ml').fontSize(10).fontColor(AppTheme.muted(this.dark))
          Blank()
          Text('1000 ml').fontSize(10).fontColor(AppTheme.muted(this.dark))
        }.width('100%')
      }
      .width('100%').padding(20)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(22)

      Column({ space: 12 }) {
        Text('常用量勺参考').fontSize(17).fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark)).width('100%')
        this.measureRow('1 茶匙', '约 5 ml')
        this.measureRow('1 汤匙', '约 15 ml')
        this.measureRow('1 杯（家用量杯）', '约 240 ml')
      }
      .width('100%').padding(18)
      .backgroundColor(AppTheme.surface(this.dark)).borderRadius(20)

    }.width('100%').alignItems(HorizontalAlign.Start)
  }

  @Builder
  measureRow(label: string, value: string) {
    Row({ space: 12 }) {
      Text(label).fontSize(14).lineHeight(22).fontColor(AppTheme.secondary(this.dark)).layoutWeight(1)
      Text(value).fontSize(14).lineHeight(22).fontColor(AppTheme.text(this.dark))
        .textAlign(TextAlign.End).constraintSize({ maxWidth: '48%' })
    }.width('100%').alignItems(VerticalAlign.Center).padding({ top: 10, bottom: 10 })
    .border({ width: { bottom: 0.5 }, color: AppTheme.line(this.dark) })
  }

  build() {
    Column({ space: 18 }) {
      PageHeader({ title: '厨房工具箱', compact: true })
      Row({ space: 22 }) {
        this.tabItem('厨房指南', 0)
        this.tabItem('单位换算', 1)
      }.width('100%')
      Scroll() {
        if (this.tab === 0) {
          this.guideList()
        } else {
          this.converter()
        }
      }.layoutWeight(1).scrollBar(BarState.Off).align(Alignment.Top)
    }
    .width('100%').height('100%')
    .constraintSize({ maxWidth: 1040 })
    .padding({ left: 20, right: 20, top: 14, bottom: 12 })
    .backgroundColor(AppTheme.bg(this.dark))
  }

  @Builder
  tabItem(title: string, index: number) {
    Column({ space: 7 }) {
      Text(title).fontSize(14)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? AppTheme.text(this.dark) : AppTheme.muted(this.dark))
      Divider().width(30).strokeWidth(3).color(this.tab === index ? AppTheme.primary : Color.Transparent).borderRadius(2)
    }.onClick(() => {
      animateTo({ duration: 220, curve: Curve.EaseOut }, () => { this.tab = index; });
    })
  }
}
