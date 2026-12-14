# 🤖 HazeBot Face App

A cute robot face app inspired by LOOI with expressive emotions, customizable colors, and speech capabilities! Built with Flutter using modern state management patterns.

<img src="release/icons/mint.png" width="150" alt="Haze on a mint background"/>

[My Day, stories and family routines](docs/family-product.md)

## 📸 Screenshots

<div align="center">

### Different Face Types & Expressions
<img src="docs/Simulator Screenshot - iPhone 16 Plus - 2025-06-15 at 03.17.41.png" width="200" alt="Dark mode"/> &nbsp;&nbsp;&nbsp;
<img src="docs/Simulator Screenshot - iPhone 16 Plus - 2025-06-15 at 03.20.14.png" width="200" alt="Light mode"/>

### Customization Options
<img src="docs/Simulator Screenshot - iPhone 16 Plus - 2025-06-15 at 03.19.57.png" width="200" alt="Settings"/> &nbsp;&nbsp;&nbsp;
<img src="docs/Simulator Screenshot - iPhone 16 Plus - 2025-06-15 at 03.18.29.png" width="200" alt="Color Picker"/>

</div>

## ✨ Features

### Do it with Haze

In **My day**, choose **Put on shoes → Show me**. Haze tries the first
shoe and asks for help with a tricky strap. Tap **Then what?** to see
what happens, or take a break together. The child decides when to mark
a step complete.

[See all six demonstrations](test/goldens/routine_scenes.png) · [Set up a routine](docs/family-product.md#plan-together)

### Stories with Haze

Choose **Play** and tap a picture. Help Haze put a feeling into words,
then pick something he can try. Each story has two illustrated endings.
Try both in English or Brazilian Portuguese, with optional read-aloud.

[Play a story together](docs/family-product.md#play-a-story-together)

![The block tower, the big drum and tiny wings with both endings](test/goldens/story_scenes.png)

### 🎭 **Expressive Emotions**
- **Happy** - Classic smile with smaller pupils
- **Surprised** - Wide eyes with oval mouth  
- **Sleepy** - Droopy pupils with straight line mouth
- **Excited** - Big pupils with rectangular grin
- **Confused** - Cross-eyed with wavy mouth
- **Love** - Heart-shaped pupils with loving expression
- **Angry** - Frowning with intense eyes
- **Winking** - One eye closed with playful expression

### 🎨 **Customization**
- **Eye Colors**: 8 different colors (cyan, blue, green, purple, orange, red, yellow, pink)
- **Mouth Colors**: 8 different colors with real-time preview
- **Face Types**: 4 different styles (Classic, LOOI, Minimal, Bean Face)

### ✨ **Animations & Interactions**
- **Automatic Blinking**: Natural blinking every 2-5 seconds
- **Touch Response**: Tap to cycle through expressions with bounce effect
- **Smooth Transitions**: Elastic animations for expression changes
- **Visual Feedback**: Glow effects when pressed

### 🗣️ **Speech Capabilities**
- Text-to-speech functionality
- Voice responses to interactions
- Customizable speech rate and pitch settings

### 🌍 **Internationalization (i18n)**
- Multi-language support with Flutter Slang
- English and Portuguese translations
- Localized speech synthesis
- Easy language switching in settings

### 🏗️ **Architecture**
- **State Management**: Flutter Bloc (Cubit) pattern
- **Code Generation**: Freezed for immutable data classes
- **Clean Architecture**: Separation of concerns with proper state management

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (>=3.8.1)
- Dart SDK

### Installation

1. **Clone the repository**
   ```bash
   git clone <your-repo-url>
   cd haze_bot_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate code (for Freezed models)**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

## 🎮 How to Use

1. **Tap the robot face** to cycle through different expressions
2. **Tap the palette icon** (top-right) to customize colors
3. **Choose face type** from the settings menu
4. **Enable speech** to hear the robot respond to interactions

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── cubits/                   # State management
│   ├── robot_face_cubit.dart
│   └── robot_face_state.dart
├── models/                   # Data models
│   └── robot_config.dart
├── widgets/                  # UI components
│   ├── robot_face_widget.dart
│   ├── classic_face.dart
│   └── looi_face.dart
└── painters/                 # Custom painters
    └── mouth_painter.dart
```

## 🛠️ Technologies Used

- **Flutter**: Cross-platform UI framework
- **Flutter Bloc**: State management
- **Freezed**: Code generation for immutable classes
- **Flutter TTS**: Text-to-speech functionality
- **Flutter Slang**: Type-safe internationalization (i18n)

## 🎨 Design Inspiration

- **LOOI App**: Horizontal robot face with expressive eyes
- **Fall Guys**: Cute bean-like character expressions
- **Vertical Layout**: Enhanced with mouth expressions for more personality

## 📱 Supported Platforms

- ✅ iOS
- ✅ Android
- ✅ Web
- ✅ macOS
- ✅ Windows
- ✅ Linux

## 🤝 Contributing

Feel free to contribute to this project! Whether it's:
- Adding new expressions
- Creating new face types
- Improving animations
- Adding sound effects

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

Made with ❤️ and Flutter
