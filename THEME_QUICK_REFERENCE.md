# Theme Quick Reference

## Quick Color Usage

```dart
import '../theme/app_theme.dart';

// Primary colors
AppTheme.primaryColor      // #003366 (main brand)
AppTheme.primaryDark       // #002244
AppTheme.primaryLight      // #0052CC

// Secondary colors
AppTheme.secondaryColor    // #00B4D8
AppTheme.secondaryLight    // #48CAE4
AppTheme.secondaryDark     // #0096C7

// Status colors
AppTheme.successColor      // #06D6A0 (green)
AppTheme.errorColor        // #EF476F (red)
AppTheme.warningColor      // #FFB703 (yellow)
AppTheme.infoColor         // #00B4D8 (blue)

// Neutral colors
AppTheme.backgroundColor   // #F8F9FA
AppTheme.surfaceColor      // #FFFFFF
AppTheme.darkTextColor     // #1F2937
AppTheme.lightTextColor    // #6B7280
AppTheme.borderColor       // #E5E7EB
AppTheme.dividerColor      // #D1D5DB
```

## Quick Text Style Usage

```dart
// Headings
Text('Title', style: AppTheme.headingLarge)      // 28px, bold
Text('Title', style: AppTheme.headingMedium)     // 24px, semibold
Text('Title', style: AppTheme.headingSmall)      // 20px, semibold

// Arabic Headings
Text('العنوان', style: AppTheme.arabicHeadingLarge)   // 24px, bold
Text('العنوان', style: AppTheme.arabicHeadingMedium)  // 20px, bold

// Body Text
Text('Content', style: AppTheme.bodyLarge)       // 16px, regular
Text('Content', style: AppTheme.bodyMedium)      // 14px, regular
Text('Content', style: AppTheme.bodySmall)       // 12px, regular

// Arabic Body Text
Text('محتوى', style: AppTheme.arabicBodyLarge)    // 16px, medium
Text('محتوى', style: AppTheme.arabicBodyMedium)   // 14px, medium

// Labels
Text('Label', style: AppTheme.labelLarge)        // 14px, semibold
Text('Label', style: AppTheme.labelMedium)       // 12px, semibold
Text('Label', style: AppTheme.labelSmall)        // 10px, semibold

// Special
Text('Button', style: AppTheme.buttonText)       // 14px, semibold, white
Text('Caption', style: AppTheme.captionText)     // 12px, light gray
```

## Quick Component Styling

### Container with Theme Color
```dart
Container(
  color: AppTheme.primaryColor,
  padding: const EdgeInsets.all(AppTheme.paddingMedium),
  child: Text('Content'),
)
```

### Success Container
```dart
Container(
  decoration: AppTheme.successContainerDecoration,
  padding: const EdgeInsets.all(16),
  child: Text('Success!'),
)
```

### Error Container
```dart
Container(
  decoration: AppTheme.errorContainerDecoration,
  padding: const EdgeInsets.all(16),
  child: Text('Error!'),
)
```

### Info Container
```dart
Container(
  decoration: AppTheme.infoContainerDecoration,
  padding: const EdgeInsets.all(16),
  child: Text('Info!'),
)
```

### Elevated Card with Shadow
```dart
Container(
  decoration: BoxDecoration(
    color: AppTheme.surfaceColor,
    borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
    boxShadow: AppTheme.softShadow,
  ),
  padding: const EdgeInsets.all(AppTheme.paddingMedium),
  child: Text('Card Content'),
)
```

### Rounded Button
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: AppTheme.primaryColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
    ),
  ),
  onPressed: () {},
  child: Text('Click Me', style: AppTheme.buttonText),
)
```

### Bordered Input
```dart
TextField(
  decoration: InputDecoration(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
      borderSide: const BorderSide(color: AppTheme.borderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
      borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
    ),
    contentPadding: const EdgeInsets.all(AppTheme.paddingMedium),
    hintText: 'Hint text',
    hintStyle: AppTheme.bodySmall,
  ),
)
```

## Spacing Constants

```dart
// Use for padding
EdgeInsets.all(AppTheme.paddingSmall)       // 8px
EdgeInsets.all(AppTheme.paddingMedium)      // 16px
EdgeInsets.all(AppTheme.paddingLarge)       // 24px

// Use for SizedBox
SizedBox(height: AppTheme.spacingSmall)     // 8px
SizedBox(height: AppTheme.spacingMedium)    // 16px
SizedBox(height: AppTheme.spacingLarge)     // 24px

// Use for border radius
BorderRadius.circular(AppTheme.borderRadiusSmall)     // 8px
BorderRadius.circular(AppTheme.borderRadiusMedium)    // 12px
BorderRadius.circular(AppTheme.borderRadiusLarge)     // 16px
```

## Shadow Options

```dart
// Soft shadow (subtle depth)
boxShadow: AppTheme.softShadow

// Medium shadow (noticeable depth)
boxShadow: AppTheme.mediumShadow

// Hard shadow (prominent depth)
boxShadow: AppTheme.hardShadow
```

## Common Patterns

### Styled Card
```dart
Container(
  decoration: BoxDecoration(
    color: AppTheme.surfaceColor,
    borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
    boxShadow: AppTheme.softShadow,
    border: Border.all(color: AppTheme.borderColor),
  ),
  padding: const EdgeInsets.all(AppTheme.paddingMedium),
  child: Column(
    children: [
      Text('Title', style: AppTheme.titleLarge),
      SizedBox(height: AppTheme.spacingSmall),
      Text('Content', style: AppTheme.bodyMedium),
    ],
  ),
)
```

### Status Message
```dart
Container(
  decoration: isSuccess
      ? AppTheme.successContainerDecoration
      : AppTheme.errorContainerDecoration,
  padding: const EdgeInsets.all(AppTheme.paddingMedium),
  child: Text(
    message,
    style: AppTheme.bodyMedium.copyWith(
      color: isSuccess ? AppTheme.successColor : AppTheme.errorColor,
    ),
  ),
)
```

### Header with Icon
```dart
Row(
  children: [
    Icon(
      Icons.check_circle,
      color: AppTheme.successColor,
      size: 24,
    ),
    SizedBox(width: AppTheme.spacingSmall),
    Text(
      'Operation Successful',
      style: AppTheme.headingSmall.copyWith(
        color: AppTheme.successColor,
      ),
    ),
  ],
)
```

### Form Layout
```dart
Padding(
  padding: const EdgeInsets.all(AppTheme.paddingMedium),
  child: Column(
    children: [
      Text('Form Title', style: AppTheme.headingMedium),
      SizedBox(height: AppTheme.spacingMedium),
      TextField(
        decoration: InputDecoration(
          labelText: 'Field Label',
          labelStyle: AppTheme.labelMedium,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
          ),
        ),
      ),
      SizedBox(height: AppTheme.spacingMedium),
      ElevatedButton(
        onPressed: () {},
        child: Text('Submit', style: AppTheme.buttonText),
      ),
    ],
  ),
)
```

## Tips & Best Practices

✅ **Always use AppTheme constants** instead of hardcoded values  
✅ **For text, apply style through `style:` parameter**  
✅ **Use `AppTheme.paddingMedium` for standard spacing**  
✅ **Apply shadows for depth on card-like elements**  
✅ **Use status colors for validation feedback**  
✅ **Apply `arabicBodyLarge` for Arabic text in RTL mode**  
✅ **Use `borderRadiusMedium` for modern, rounded corners**  
✅ **Combine colors with `withValues(alpha: 0.1)` for backgrounds**  

## File Location
`lib/theme/app_theme.dart`

## Import Statement
```dart
import '../theme/app_theme.dart';
```
