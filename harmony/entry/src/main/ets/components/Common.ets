import { CategoryInfo } from '../models/Models';
import { AppTheme } from '../utils/Theme';
import { AppIcon } from './AppIcon';

@Component
export struct Pill {
  @Prop text: string = '';
  @Prop color: string = '#687065';
  @Prop filled: boolean = false;
  @Prop small: boolean = false;

  build() {
    Text(this.text)
      .fontSize(this.small ? 10 : 12)
      .fontColor(this.filled ? '#FFFFFF' : this.color)
      .fontWeight(this.filled ? FontWeight.Medium : FontWeight.Normal)
      .padding({ left: this.small ? 8 : 11, right: this.small ? 8 : 11, top: this.small ? 4 : 6, bottom: this.small ? 4 : 6 })
      .backgroundColor(this.filled ? this.color : AppTheme.alpha(this.color, 0.08))
      .borderRadius(20)
      .maxLines(1)
  }
}

@Component
export struct SectionTitle {
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Row() {
      Column({ space: 4 }) {
        Text(this.title)
          .fontSize(20)
          .fontFamily('Cook Serif')
          .fontWeight(FontWeight.Bold)
          .fontColor(AppTheme.text(this.dark))
          .maxLines(1)
        if (this.subtitle.length > 0) {
          Text(this.subtitle)
            .fontSize(11)
            .lineHeight(16)
            .fontColor(AppTheme.secondary(this.dark))
            .maxLines(1)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.actionText.length > 0) {
        Row({ space: 2 }) {
          Text(this.actionText).fontSize(12).fontColor(AppTheme.secondary(this.dark))
          AppIcon({ name: 'arrowRight', iconSize: 17, color: AppTheme.secondary(this.dark) })
        }
        .height(36)
        .padding({ left: 8 })
        .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

@Component
export struct CategoryMark {
  @Prop category: CategoryInfo = {
    key: 'all', name: '家常', english: 'HOME', mark: '食', color: '#8A7962', description: '家常味道'
  };
  @Prop markSize: number = 46;
  @Prop radius: number = 16;

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(AppTheme.alpha(this.category.color, 0.16))
      Circle({ width: this.markSize * 2.2, height: this.markSize * 2.2 })
        .fill(AppTheme.alpha(this.category.color, 0.09))
        .position({ x: '48%', y: '-24%' })
      Text(this.category.mark)
        .fontSize(this.markSize)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(this.category.color)
        .opacity(0.88)
      Text(this.category.english)
        .fontSize(7)
        .letterSpacing(1.8)
        .fontColor(AppTheme.alpha(this.category.color, 0.58))
        .position({ x: 10, y: 9 })
    }
    .clip(true)
    .borderRadius(this.radius)
  }
}

@Component
export struct EmptyState {
  @Prop icon: string = 'pot';
  @Prop title: string = '这里还空着';
  @Prop message: string = '';
  @Prop actionText: string = '';
  onAction: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Column({ space: 13 }) {
      Stack() {
        Circle({ width: 96, height: 96 }).fill(AppTheme.soft(this.dark))
        AppIcon({ name: this.icon, iconSize: 42, color: AppTheme.muted(this.dark) })
      }
      Text(this.title)
        .fontSize(18)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
      if (this.message.length > 0) {
        Text(this.message)
          .fontSize(13)
          .lineHeight(21)
          .textAlign(TextAlign.Center)
          .fontColor(AppTheme.secondary(this.dark))
          .constraintSize({ maxWidth: 300 })
      }
      if (this.actionText.length > 0) {
        Text(this.actionText)
          .fontSize(13)
          .fontColor(Color.White)
          .padding({ left: 22, right: 22, top: 11, bottom: 11 })
          .backgroundColor(AppTheme.primary)
          .borderRadius(24)
          .margin({ top: 4 })
          .onClick(() => this.onAction())
      }
    }
    .width('100%')
    .padding({ left: 32, right: 32, top: 54, bottom: 54 })
    .justifyContent(FlexAlign.Center)
  }
}

@Component
export struct PageHeader {
  @Prop eyebrow: string = '';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop compact: boolean = false;
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Column({ space: this.compact ? 4 : 6 }) {
      if (this.eyebrow.length > 0) {
        Text(this.eyebrow)
          .fontSize(9)
          .letterSpacing(2.2)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.primary)
      }
      Text(this.title)
        .fontSize(this.compact ? 26 : 30)
        .lineHeight(this.compact ? 34 : 38)
        .fontFamily('Cook Serif')
        .fontWeight(FontWeight.Bold)
        .fontColor(AppTheme.text(this.dark))
        .maxLines(2)
      if (this.subtitle.length > 0) {
        Text(this.subtitle)
          .fontSize(12)
          .lineHeight(19)
          .fontColor(AppTheme.secondary(this.dark))
          .maxLines(this.compact ? 1 : 3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }
}

@Component
export struct SearchEntry {
  @Prop placeholder: string = '搜索菜名或手边食材';
  @Prop compact: boolean = false;
  onTap: () => void = () => {};
  @StorageProp('darkMode') dark: boolean = false;

  build() {
    Row({ space: 10 }) {
      AppIcon({ name: 'search', iconSize: 23, color: AppTheme.primary })
      Text(this.placeholder)
        .fontSize(13)
        .fontColor(AppTheme.muted(this.dark))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
      Text('搜索')
        .fontSize(11)
        .fontColor(AppTheme.primary)
        .padding({ left: 10, right: 10, top: 5, bottom: 5 })
        .backgroundColor(AppTheme.primarySoft(this.dark))
        .borderRadius(14)
    }
    .width('100%')
    .height(this.compact ? 44 : 48)
    .padding({ left: 14, right: 10 })
    .backgroundColor(AppTheme.surface(this.dark))
    .borderRadius(16)
    .border({ width: 0.7, color: AppTheme.line(this.dark) })
    .onClick(() => this.onTap())
    .accessibilityText('打开菜谱搜索')
  }
}
