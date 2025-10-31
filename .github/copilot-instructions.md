# Photo Gallery App - AI Agent Instructions

## Project Overview
This is a Flutter mobile application that allows users to capture photos using the device camera and display them in a responsive grid gallery. The app saves photos locally and handles permissions gracefully.

## Architecture
- **Single-screen app** with `GalleryScreen` as the main widget
- **Local storage** using `path_provider` to save images in `documents/photos/`
- **Permission handling** with `permission_handler` for camera and storage access
- **Image management** using `image_picker` for camera capture

## Key Components
- `GalleryScreen`: StatefulWidget managing photo list and UI
- `GridView.builder`: Displays photos in 3-column responsive grid
- `FloatingActionButton`: Triggers camera capture
- Error dialogs for permission failures and capture errors

## Developer Workflows
- **Setup**: Run `flutter pub get` to install dependencies
- **Run**: Use `flutter run` for device/emulator testing
- **Build**: Standard Flutter build commands (`flutter build apk`/`flutter build ios`)
- **Permissions**: Test on real devices for camera/storage permissions

## Code Patterns
- **Async operations**: Use `async/await` for image picking and permission requests
- **Error handling**: Show `AlertDialog` for user-friendly error messages
- **State management**: Simple `setState` for photo list updates
- **File naming**: Timestamp-based filenames (`${DateTime.now().millisecondsSinceEpoch}.jpg`)
- **UI responsiveness**: `GridView` with fixed cross-axis count adapts to screen sizes

## Dependencies & Integration
- `image_picker: ^1.0.4` - Camera photo capture
- `permission_handler: ^11.0.1` - Runtime permissions
- `path_provider: ^2.1.2` - Local file system access
- All packages require proper iOS/Android configuration in platform-specific files

## Common Tasks
- **Add new features**: Extend `GalleryScreen` with additional widgets
- **Modify UI**: Update `GridView` properties for different layouts
- **Add permissions**: Use `Permission` enum and `request()` method
- **Handle errors**: Wrap async calls in try-catch, show dialogs

## File Structure
```
lib/
  main.dart          # Main app and gallery screen
pubspec.yaml         # Dependencies and app config
README.md           # Setup and usage instructions
```

## Best Practices
- Always check permissions before camera operations
- Save images immediately after capture for persistence
- Use meaningful Vietnamese comments for maintainability
- Test on both Android and iOS devices for permission handling
- Handle null returns from `pickImage()` gracefully