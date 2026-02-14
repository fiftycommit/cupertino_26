# cupertino_26

iOS 26-style Cupertino widgets for Flutter that work on **all platforms** (iOS, Android, Web, macOS, Windows, Linux).

## Widgets

### IOS26SegmentedControl

Animated segmented control with a sliding thumb indicator.

```dart
IOS26SegmentedControl(
  tabs: const ["Profil 1", "Profil 2", "Profil 3"],
  initialIndex: 0,
  onValueChanged: (index) => print('Selected: $index'),
  // Optional customization:
  thumbColor: const Color(0xFFFF3B30),
  activeTextColor: Colors.white,
  inactiveTextColor: Colors.white,
  backgroundColor: Colors.black12,
)
```

### IOS26Slider

Pill-thumb slider with a thick track, tap + drag, and optional snap divisions.

```dart
IOS26Slider(
  value: _value,
  min: 0,
  max: 100,
  onChanged: (v) => setState(() => _value = v),
  // Optional:
  divisions: 10,
  activeColor: CupertinoColors.systemRed,
  thumbWidth: 62,
  thumbHeight: 34,
)
```

### IOS26Switch

Scalable toggle switch with tap and horizontal drag support.

```dart
IOS26Switch(
  value: _isOn,
  onChanged: (v) => setState(() => _isOn = v),
  // Optional:
  height: 28.0,
  activeColor: const Color(0xFF35C759),
)
```

## Installation

Add this to your `pubspec.yaml`:

```yaml
dependencies:
  cupertino_26:
    path: ../package_cupertino_26
```

Then import it:

```dart
import 'package:cupertino_26/cupertino_26.dart';
```
