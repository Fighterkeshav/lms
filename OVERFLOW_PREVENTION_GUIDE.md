# Overflow Prevention Guide

## 🎯 Quick Reference

### Common Overflow Scenarios & Solutions

#### 1. Text in Row
```dart
// ❌ WRONG - Will overflow
Row(
  children: [
    Text('Very long username that will overflow'),
    Icon(Icons.star),
  ],
)

// ✅ CORRECT - Use Flexible
Row(
  children: [
    Flexible(
      child: Text(
        'Very long username',
        overflow: TextOverflow.ellipsis,
      ),
    ),
    Icon(Icons.star),
  ],
)
```

#### 2. Multiple Widgets in Row
```dart
// ❌ WRONG
Row(
  children: [
    Text('Label'),
    Text('Value'),
    Icon(Icons.arrow),
  ],
)

// ✅ CORRECT - Use Expanded/Flexible
Row(
  children: [
    Text('Label'),
    Expanded(child: Text('Value')),
    Icon(Icons.arrow),
  ],
)
```

#### 3. Long Content in Dialog
```dart
// ❌ WRONG
AlertDialog(
  content: Column(
    children: [
      // Many widgets
    ],
  ),
)

// ✅ CORRECT - Use SingleChildScrollView
AlertDialog(
  content: SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Many widgets
      ],
    ),
  ),
)
```

#### 4. User-Generated Content
```dart
// ❌ WRONG - Regular Text
Text(userMessage)

// ✅ CORRECT - SelectableText with wrapping
SelectableText(
  userMessage,
  style: TextStyle(fontSize: 14),
)
```

## 🛠️ Use Safe Widgets

### SafeRow
Automatically prevents overflow in rows:

```dart
import 'package:flutter_lms/core/widgets/safe_row.dart';

SafeRow(
  children: [
    Text('Any text'),
    Icon(Icons.star),
    Text('More text'),
  ],
)
```

### SafeColumn
Adds scrolling to columns:

```dart
import 'package:flutter_lms/core/widgets/safe_row.dart';

SafeColumn(
  children: [
    // Many widgets
  ],
)
```

## 📏 Responsive Sizing

### Screen Width Breakpoints
```dart
final screenWidth = MediaQuery.of(context).size.width;

if (screenWidth < 600) {
  // Mobile
} else if (screenWidth < 1200) {
  // Tablet
} else {
  // Desktop
}
```

### Responsive Width Example
```dart
final width = MediaQuery.of(context).size.width;
final responsiveWidth = width < 600 
    ? width * 0.65  // 65% on mobile
    : 260.0;        // Fixed on desktop
```

## ✅ Checklist Before Committing

- [ ] All Text widgets in Row/Column wrapped in Flexible/Expanded
- [ ] Long content uses SingleChildScrollView
- [ ] User content uses SelectableText
- [ ] Dialogs have proper constraints
- [ ] Tested on mobile (320px width)
- [ ] Tested on tablet (768px width)
- [ ] Tested on desktop (1920px width)
- [ ] No overflow warnings in console

## 🔍 Testing Tips

### 1. Use Flutter DevTools
- Check for overflow warnings
- Inspect widget tree
- Test different screen sizes

### 2. Test with Long Content
```dart
// Test with very long strings
final testString = 'A' * 1000;
```

### 3. Test Screen Sizes
```dart
// In main.dart or test
MaterialApp(
  builder: (context, child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        size: Size(320, 640), // Test mobile
      ),
      child: child!,
    );
  },
)
```

## 🚨 Common Mistakes

### 1. Forgetting Flexible
```dart
// ❌ WRONG
Row(children: [Text('Long'), Text('Text')])

// ✅ CORRECT
Row(children: [Flexible(child: Text('Long')), Text('Text')])
```

### 2. Not Using mainAxisSize
```dart
// ❌ WRONG - Takes full height
Column(children: [...])

// ✅ CORRECT - Only needed height
Column(
  mainAxisSize: MainAxisSize.min,
  children: [...],
)
```

### 3. Nested Rows Without Constraints
```dart
// ❌ WRONG
Row(
  children: [
    Row(children: [Text('A'), Text('B')]),
    Text('C'),
  ],
)

// ✅ CORRECT
Row(
  children: [
    Flexible(
      child: Row(children: [Text('A'), Text('B')]),
    ),
    Text('C'),
  ],
)
```

## 📚 Resources

- [Flutter Layout Cheat Sheet](https://medium.com/flutter-community/flutter-layout-cheat-sheet-5363348d037e)
- [Understanding Constraints](https://docs.flutter.dev/ui/layout/constraints)
- [Common Layout Errors](https://docs.flutter.dev/testing/common-errors)

---

**Remember**: When in doubt, wrap it in Flexible or Expanded!
