# Custom SnackBar Widget Guide

## Overview
A beautiful, theme-integrated custom snack bar widget for displaying error, warning, success, and info messages with modern styling and animations.

## Features

✨ **Beautiful Design**
- Color-coded by message type (error, warning, success, info)
- Icons for visual clarity
- Floating behavior with rounded corners
- Soft shadow for depth

🎨 **Theme Integration**
- Uses AppTheme colors
- Consistent typography
- Professional appearance

🚀 **Easy to Use**
- Simple API with helper methods
- Multiple variants for different message types
- Customizable duration

⚡ **Performance**
- Lightweight implementation
- No external dependencies
- Smooth animations

## Message Types

### Success (Green)
```dart
CustomSnackBar.showSuccess(
  context,
  message: 'Operation successful!',
)
```
- Color: `AppTheme.successColor` (#06D6A0)
- Icon: `Icons.check_circle`
- Background: Green with 95% opacity
- Text: White

### Error (Red)
```dart
CustomSnackBar.showError(
  context,
  message: 'Something went wrong',
)
```
- Color: `AppTheme.errorColor` (#EF476F)
- Icon: `Icons.error`
- Background: Red with 95% opacity
- Text: White

### Warning (Gold)
```dart
CustomSnackBar.showWarning(
  context,
  message: 'Please check your input',
)
```
- Color: `AppTheme.warningColor` (#FFB703)
- Icon: `Icons.warning`
- Background: Gold with 95% opacity
- Text: Dark gray/black

### Info (Blue)
```dart
CustomSnackBar.showInfo(
  context,
  message: 'Important information',
)
```
- Color: `AppTheme.infoColor` (#00B4D8)
- Icon: `Icons.info`
- Background: Blue with 95% opacity
- Text: White

## Usage Examples

### Basic Usage (Error)
```dart
import '../widgets/custom_snack_bar.dart';

// In your widget
CustomSnackBar.showError(
  context,
  message: 'Invalid application ID',
);
```

### Basic Usage (Success)
```dart
CustomSnackBar.showSuccess(
  context,
  message: 'Verification completed successfully!',
);
```

### Custom Duration
```dart
CustomSnackBar.showError(
  context,
  message: 'Error message',
  duration: const Duration(seconds: 5),  // Default is 4 seconds for errors
);
```

### Generic Show with Options
```dart
CustomSnackBar.show(
  context,
  message: 'Please check your connection',
  type: SnackBarType.warning,
  duration: const Duration(seconds: 4),
);
```

### In Form Validation
```dart
if (appId.isEmpty) {
  CustomSnackBar.showError(
    context,
    message: 'الرجاء إدخال معرف التطبيق',
  );
  return;
}
```

### With Navigation
```dart
CustomSnackBar.showSuccess(
  context,
  message: 'تم حفظ البيانات بنجاح',
);

Future.delayed(const Duration(seconds: 2), () {
  if (mounted) {
    Navigator.pushReplacementNamed(context, '/home');
  }
});
```

## Visual Examples

### Error SnackBar
```
┌─────────────────────────────────────────┐
│ ✗ الرجاء إدخال معرف التطبيق الصحيح    │
│   (Red background, white text)          │
└─────────────────────────────────────────┘
```

### Success SnackBar
```
┌─────────────────────────────────────────┐
│ ✓ تم التحقق بنجاح!                     │
│   (Green background, white text)        │
└─────────────────────────────────────────┘
```

### Warning SnackBar
```
┌─────────────────────────────────────────┐
│ ⚠ الصورة غير واضحة، حاول مجددا        │
│   (Gold background, dark text)          │
└─────────────────────────────────────────┘
```

### Info SnackBar
```
┌─────────────────────────────────────────┐
│ ℹ جاري التحقق من بيانتك...              │
│   (Blue background, white text)         │
└─────────────────────────────────────────┘
```

## API Reference

### Static Methods

#### `show()`
```dart
static void show(
  BuildContext context, {
  required String message,
  SnackBarType type = SnackBarType.info,
  Duration duration = const Duration(seconds: 3),
  SnackBarAction? action,
})
```
Generic method to show a snack bar with custom type and duration.

#### `showSuccess()`
```dart
static void showSuccess(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 3),
})
```
Show a success snack bar (3 seconds by default).

#### `showError()`
```dart
static void showError(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 4),
})
```
Show an error snack bar (4 seconds by default for more time to read).

#### `showWarning()`
```dart
static void showWarning(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 3),
})
```
Show a warning snack bar (3 seconds by default).

#### `showInfo()`
```dart
static void showInfo(
  BuildContext context, {
  required String message,
  Duration duration = const Duration(seconds: 3),
})
```
Show an info snack bar (3 seconds by default).

## Styling Details

### Colors
- **Success**: `#06D6A0` with 95% opacity
- **Error**: `#EF476F` with 95% opacity
- **Warning**: `#FFB703` with 95% opacity
- **Info**: `#00B4D8` with 95% opacity

### Layout
- **Icon Size**: 24px
- **Icon-Text Gap**: 12px
- **Vertical Padding**: 12px
- **Horizontal Padding**: 16px
- **Margin**: 16px on all sides
- **Border Radius**: 12px (medium)
- **Elevation**: 8px

### Typography
- **Font Size**: 14px (body medium)
- **Font Weight**: 500 (medium)
- **Line Height**: 1.5
- **Max Lines**: 3 with ellipsis

### Behavior
- **Position**: Floating (over content)
- **Animation**: Smooth slide-in/out
- **Dismissible**: Swipe up to dismiss
- **Auto-dismiss**: After duration expires

## Common Patterns

### API Error Handling
```dart
try {
  await provider.setApplicationId(appId);
} catch (e) {
  CustomSnackBar.showError(
    context,
    message: 'Failed to verify: ${e.toString()}',
  );
}
```

### Form Validation
```dart
if (!isValid) {
  CustomSnackBar.showWarning(
    context,
    message: 'Please fill in all required fields',
  );
  return;
}

CustomSnackBar.showSuccess(context, message: 'Form submitted!');
```

### Status Updates
```dart
if (isLoading) {
  CustomSnackBar.showInfo(context, message: 'Processing your request...');
}

if (isComplete) {
  CustomSnackBar.showSuccess(context, message: 'Done!');
}

if (hasError) {
  CustomSnackBar.showError(context, message: 'An error occurred');
}
```

### With Arabic Content
```dart
CustomSnackBar.showError(
  context,
  message: 'الرجاء إدخال معرف تطبيق صحيح',
);

CustomSnackBar.showSuccess(
  context,
  message: 'تم التحقق بنجاح! شكراً لاستخدامك JEKI SELFIE',
);
```

## Comparison: SnackBar vs Alert Dialog

### Before (Alert Dialog)
```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('خطأ'),
    content: Text(message),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('حسناً'),
      ),
    ],
  ),
);
```
❌ Blocks user interaction  
❌ Requires explicit dismissal  
❌ Generic appearance  
❌ Takes up more screen space

### After (Custom SnackBar)
```dart
CustomSnackBar.showError(context, message: message);
```
✅ Non-blocking  
✅ Auto-dismisses  
✅ Beautiful, themed appearance  
✅ Takes minimal screen space  
✅ One-line code

## Integration in Screens

Already implemented in:
- ✅ `verification_screen.dart` - Using custom snack bars instead of dialogs

Ready to integrate in:
- ⏳ `welcome_screen.dart`
- ⏳ `history_screen.dart`
- ⏳ Other screens as needed

## Tips & Best Practices

✅ **Use Appropriate Types**
- Error: For failures and validation issues
- Warning: For cautions and alerts
- Success: For confirmations and completions
- Info: For notifications and status updates

✅ **Keep Messages Concise**
- Max 3 lines
- Clear and actionable
- Arabic or English depending on context

✅ **Set Appropriate Duration**
- Info: 3 seconds (default)
- Success: 3 seconds (default)
- Warning: 3 seconds (default)
- Error: 4 seconds (longer to read)

✅ **No Abuse**
- Don't show multiple snack bars at once
- ScaffoldMessenger automatically queues them
- Clear previous messages before new ones if needed

✅ **Pair with Loading**
- Use before async operations
- Clear before showing result

## Customization

### Add Custom SnackBar Type
```dart
// In custom_snack_bar.dart, add new case to _getTypeStyles():
case SnackBarType.custom:
  return (
    Color(0xFF...).withValues(alpha: 0.95),
    Colors.white,
    Icons.star,
  );
```

### Change Duration Defaults
Edit the helper methods to adjust default durations per type.

### Modify Colors
Update the color references in `_getTypeStyles()` or use AppTheme variants.

## File Location
`lib/widgets/custom_snack_bar.dart`

## Import Statement
```dart
import '../widgets/custom_snack_bar.dart';
```

## Enum Reference
```dart
enum SnackBarType { 
  success,  // Green - #06D6A0
  error,    // Red - #EF476F
  warning,  // Gold - #FFB703
  info,     // Blue - #00B4D8
}
```

## Performance Notes
- Zero performance impact
- Uses Flutter built-in ScaffoldMessenger
- Lightweight widget tree
- Efficient animations
- Single line of code to show

## Accessibility
- ✅ Icons for visual clarity
- ✅ Color + text (not color alone)
- ✅ Readable font size (14px)
- ✅ High contrast ratios
- ✅ Dismissible by gesture
- ✅ Auto-dismiss after duration

## Browser & Platform Support
- ✅ Android
- ✅ iOS
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux
