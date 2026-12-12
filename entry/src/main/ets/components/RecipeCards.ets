import { Recipe } from '../models/Models';
import { Format } from '../utils/Format';
import { AppMotion } from '../utils/Motion';
import { AppStore } from '../utils/Store';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from './AppIcon';
import { CategoryMark } from './Common';

@Component
export struct FavoriteButton {
  @Prop recipeId: number = 0;
  @Prop light: boolean = false;
  @Prop iconSize: number = 21;
  @StorageProp('favorites') favorites: number[] = [];
  @StorageProp('darkMode') dark: boolean = false;
  @State pop: boolean = false;
  private popTimer: number = -1;

  aboutToDisappear(): void {
    if (this.popTimer >= 0) {
      clearTimeout(this.popTimer);
      this.popTimer = -1;
    }
  }

  build() {
    Stack() {
      Circle({ width: 46, height: 46 })
        .fill(this.light ? '#521B1D18' : (this.isFavorite() ? AppTheme.primarySoft(this.dark) : AppTheme.alpha(AppTheme.surface(this.dark), 0.94)))
      AppIcon({
        name: 'heart',
        iconSize: this.iconSize,
        color: this.isFavorite() ? AppTheme.primary : (this.light ? '#FFFFFF' : '#4B5047'),
        filled: this.isFavorite()
      })
      .scale({ x: this.pop ? 1.24 : 1, y: this.pop ? 1.24 : 1 })
    }
    .width(52)
    .height(52)
    .onClick(() => {
      if (this.popTimer >= 0) {
        clearTimeout(this.popTimer);
      }
      AppMotion.run(this.getUIContext(), AppMotion.springParam(0.22, 0.68), () => { this.pop = true; });
      AppStore.toggleFavorite(this.recipeId);
      this.popTimer = setTimeout(() => {
        this.popTimer = -1;
        AppMotion.run(this.getUIContext(), AppMotion.springParam(0.30, 0.84), () => { this.pop = false; });
      }, 110);
    })
    .accessibilityText(this.isFavorite() ? '取消收藏' : '收藏菜谱')
  }

  private isFavorite(): boolean {
    return this.favorites.includes(this.recipeId);
  }
}

@Component
export struct RecipeCard {
  @Prop recipeId: number = 0;
  @Prop index: number = 0;
  @State pressed: boolean = false;
  @State entered: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Column({ space: 0 }) {
      Stack({ alignContent: Alignment.TopEnd }) {
        if (this.recipe().cover.length > 0 && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe().cover}`))
            .width('100%')
            .height('100%')
            .objectFit(ImageFit.Cover)
            .onError(() => { this.imageFailed = true; })
        } else {
          CategoryMark({ category: Format.category(this.recipe().category), markSize: 44, radius: 0 })
        }

        FavoriteButton({ recipeId: this.recipeId, light: this.recipe().cover.length > 0, iconSize: 20 })
          .margin({ top: 5, right: 5 })
      }
      .width('100%')
      .aspectRatio(1.48)
      .clip(true)
      .borderRadius({ topLeft: 17, topRight: 17 })
      .backgroundColor(AppTheme.soft(this.dark))

      Column({ space: 7 }) {
        Text(this.recipe().name)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.text(this.dark))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        Row({ space: 7 }) {
          Text(Format.category(this.recipe().category).name)
            .fontSize(10)
            .fontColor(Format.category(this.recipe().category).color)
            .maxLines(1)
          if (this.recipe().minutes > 0) {
            Circle({ width: 3, height: 3 }).fill(AppTheme.muted(this.dark))
            Row({ space: 3 }) {
              AppIcon({ name: 'clock', iconSize: 13, color: AppTheme.muted(this.dark) })
              Text(this.recipe().duration)
                .fontSize(10)
                .fontColor(AppTheme.secondary(this.dark))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
          }
          Blank()
        }
        .width('100%')
      }
      .padding({ left: 12, right: 12, top: 11, bottom: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .clip(true)
    .scale({ x: this.pressed ? 0.972 : 1, y: this.pressed ? 0.972 : 1 })
    .opacity(this.entered ? 1 : 0)
    .translate({ y: this.entered ? 0 : 12 })
    .onAppear(() => {
      const isInitialBatch = this.index < 6;
      const delay = isInitialBatch ? this.index * 26 : 0;
      const duration = isInitialBatch ? 260 : 160;
      AppMotion.run(this.getUIContext(), AppMotion.easeParam(duration, delay), () => {
        this.entered = true;
      });
    })
    .onTouch((event: TouchEvent) => {
      AppMotion.onTouchPress(event, this.getUIContext(), this.pressed, (v: boolean) => { this.pressed = v; });
    })
    .onClick(() => this.onOpen(this.recipeId))
    .accessibilityText(`${this.recipe().name}，${Format.category(this.recipe().category).name}`)
  }
}

@Component
export struct RecipeRow {
  @Prop recipeId: number = 0;
  @Prop showCategory: boolean = true;
  @State pressed: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Row({ space: 12 }) {
      Stack() {
        if (this.recipe().cover && !this.imageFailed) {
          Image($rawfile(`images/${this.recipe().cover}`))
            .width('100%').height('100%').objectFit(ImageFit.Cover)
            .onError(() => { this.imageFailed = true; })
        } else {
          CategoryMark({ category: Format.category(this.recipe().category), markSize: 32, radius: 14 })
        }
      }
      .width(92)
      .height(92)
      .borderRadius(14)
      .clip(true)
      .backgroundColor(AppTheme.soft(this.dark))

      Column({ space: 5 }) {
        Row() {
          Text(this.recipe().name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(AppTheme.text(this.dark))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
          FavoriteButton({ recipeId: this.recipeId, iconSize: 19 })
        }
        .width('100%')

        Text(this.recipe().summary || this.recipe().title)
          .fontSize(11)
          .lineHeight(17)
          .fontColor(AppTheme.secondary(this.dark))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        Row({ space: 7 }) {
          if (this.showCategory) {
            Text(Format.category(this.recipe().category).name)
              .fontSize(10)
              .fontColor(Format.category(this.recipe().category).color)
          }
          if (this.recipe().minutes > 0) {
            Text(this.recipe().duration).fontSize(10).fontColor(AppTheme.muted(this.dark)).maxLines(1)
          }
          Text(`难度 ${this.recipe().difficulty}/5`).fontSize(10).fontColor(AppTheme.muted(this.dark)).maxLines(1)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .height(92)
      .alignItems(HorizontalAlign.Start)
      .padding({ top: 1, bottom: 1, right: 6 })
    }
    .width('100%')
    .padding(9)
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(17)
    .border({ width: 0.6, color: AppTheme.line(this.dark) })
    .scale({ x: this.pressed ? 0.985 : 1, y: this.pressed ? 0.985 : 1 })
    .onTouch((event: TouchEvent) => {
      AppMotion.onTouchPress(event, this.getUIContext(), this.pressed, (v: boolean) => { this.pressed = v; });
    })
    .onClick(() => this.onOpen(this.recipeId))
  }
}

@Component
export struct HeroRecipeCard {
  @Prop recipeId: number = 0;
  @Prop cardHeight: number = 258;
  @Prop eyebrow: string = '今日灵感';
  @State pressed: boolean = false;
  @State imageFailed: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;
  onOpen: (id: number) => void = () => {};

  recipe(): Recipe {
    return Format.recipe(this.recipeId);
  }

  build() {
    Stack({ alignContent: Alignment.BottomStart }) {
      if (this.recipe().cover && !this.imageFailed) {
        Image($rawfile(`images/${this.recipe().coverFull || this.recipe().cover}`))
          .width('100%').height('100%').objectFit(ImageFit.Cover)
          .onError(() => { this.imageFailed = true; })
      } else {
        CategoryMark({ category: Format.category(this.recipe().category), markSize: 82, radius: 22 })
      }
      Column()
        .width('100%').height('100%')
        .linearGradient({
          angle: 180,
          colors: [['#00000000', 0.28], ['#1417121F', 0.5], ['#E6141712', 1.0]]
        })

      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Text(this.eyebrow)
            .fontSize(9).letterSpacing(1.2).fontColor('#F6E8D6')
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor('#1FFFFFFF').borderRadius(16)
          Text(Format.category(this.recipe().category).name)
            .fontSize(10).fontColor('#B3FFFFFF')
        }
        Text(this.recipe().name)
          .fontSize(29)
          .lineHeight(36)
          .fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 11 }) {
          if (this.recipe().minutes > 0) {
            Row({ space: 4 }) {
              AppIcon({ name: 'clock', iconSize: 17, color: '#CCFFFFFF' })
              Text(this.recipe().duration).fontSize(11).fontColor('#CCFFFFFF').maxLines(1)
            }
          }
          Row({ space: 4 }) {
            AppIcon({ name: 'flame', iconSize: 15, color: '#CCFFFFFF' })
            Text(`${this.recipe().difficulty}/5`).fontSize(11).fontColor('#CCFFFFFF')
          }
          Blank()
          Row({ space: 4 }) {
            Text('开始做').fontSize(12).fontColor('#FFFFFF')
            AppIcon({ name: 'arrowRight', iconSize: 19, color: '#FFFFFF' })
          }
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding(18)

      Row() {
        Blank()
        FavoriteButton({ recipeId: this.recipeId, light: true, iconSize: 21 })
      }
      .width('100%')
      .padding({ top: 8, right: 8 })
      .position({ x: 0, y: 0 })
      .hitTestBehavior(HitTestMode.Transparent)
    }
    .width('100%')
    .height(this.cardHeight)
    .borderRadius(22)
    .clip(true)
    .scale({ x: this.pressed ? 0.985 : 1, y: this.pressed ? 0.985 : 1 })
    .onTouch((event: TouchEvent) => {
      AppMotion.onTouchPress(event, this.getUIContext(), this.pressed, (v: boolean) => { this.pressed = v; });
    })
    .onClick(() => this.onOpen(this.recipeId))
  }
}
