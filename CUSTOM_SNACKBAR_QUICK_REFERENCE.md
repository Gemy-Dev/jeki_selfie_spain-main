# Custom SnackBar - Quick Reference

## One-Line Examples

### Show Error (Red)
```dart
CustomSnackBar.showError(context, message: 'Something went wrong');
```

### Show Success (Green)
```dart
CustomSnackBar.showSuccess(context, message: 'Operation successful!');
```

### Show Warning (Gold)
```dart
CustomSnackBar.showWarning(context, message: 'Please check your input');
```

### Show Info (Blue)
```dart
CustomSnackBar.showInfo(context, message: 'Important information');
```

## With Custom Duration

```dart
CustomSnackBar.showError(
  context,
  message: 'Error message',
  duration: const Duration(seconds: 5),
);
```

## All Type Variations

| Type | Color | Icon | Method |
|------|-------|------|--------|
| Error | Red (#EF476F) | ✗ error | `showError()` |
| Success | Green (#06D6A0) | ✓ check_circle | `showSuccess()` |
| Warning | Gold (#FFB703) | ⚠ warning | `showWarning()` |
| Info | Blue (#00B4D8) | ℹ info | `showInfo()` |

## Common Use Cases

### Form Validation
```dart
if (email.isEmpty) {
  CustomSnackBar.showWarning(context, message: 'Please enter email');
  return;
}
```

### API Errors
```dart
try {
  await api.verify(data);
  CustomSnackBar.showSuccess(context, message: 'Verified!');
} catch (e) {
  CustomSnackBar.showError(context, message: 'Verification failed');
}
```

### Status Messages
```dart
CustomSnackBar.showInfo(context, message: 'Processing...');
```

## In Arabic

```dart
CustomSnackBar.showError(context, message: 'خطأ في التحقق');
CustomSnackBar.showSuccess(context, message: 'تم التحقق بنجاح!');
CustomSnackBar.showWarning(context, message: 'الرجاء المحاولة مجددا');
CustomSnackBar.showInfo(context, message: 'جاري المعالجة...');
```

## Import
```dart
import '../widgets/custom_snack_bar.dart';
```

## Duration Defaults
- **Error**: 4 seconds (longer to read)
- **Success**: 3 seconds
- **Warning**: 3 seconds
- **Info**: 3 seconds

## Features
✅ Beautiful theme colors  
✅ Automatic icons  
✅ Floating behavior  
✅ Auto-dismiss  
✅ Rounded corners  
✅ Shadow effect  
✅ Non-blocking  
✅ Easy customization

## Styling
- Font size: 14px (medium)
- Padding: 12px vertical, 16px horizontal
- Margin: 16px all sides
- Border radius: 12px
- Elevation: 8px
- Icons: 24px size
- Color opacity: 95%

## Enum Values
```dart
SnackBarType.success  // Green
SnackBarType.error    // Red
SnackBarType.warning  // Gold
SnackBarType.info     // Blue
```

## Generic Method
For full control, use the generic `show()` method:

```dart
CustomSnackBar.show(
  context,
  message: 'Custom message',
  type: SnackBarType.warning,
  duration: const Duration(seconds: 5),
);
```
