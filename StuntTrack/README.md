# 🏆 StuntTrack iOS App

> A comprehensive iOS app for tracking cheerleading routines, attempts, and team performance built with **SwiftUI** and **Core Data**.

---

## ✨ Features

### 🏅 Team Management
- **View all teams** with performance metrics
- **Add new teams** with simple forms
- **Delete teams** with confirmation dialogs
- **Search and filter** teams in real-time
- **Real-time hit rate** calculations

### 📊 Attempt Tracking
- **Log stunt attempts** with detailed categorization
- **Track performance metrics**: falls, bubbles, tumbles, and more
- **Add optional deductions** and notes
- **Quick attempt logging** with customizable defaults
- **Real-time validation** and error handling

### 🥇 Leaderboard
- **Real-time team rankings** with live updates
- **Multiple sorting options**: hit rate, attempts, deductions, name
- **Visual rank indicators**: 🥇 gold, 🥈 silver, 🥉 bronze
- **Pull-to-refresh** functionality
- **Search and filter** capabilities

### ⚙️ Settings & Configuration
- **Customizable theme colors** (Green, Blue, Purple, Orange, Red)
- **Default deduction values** with sliders
- **Auto-save preferences** for data integrity
- **Data export/import** options (JSON, CSV, PDF)
- **App preferences** management

### 💾 Data Persistence
- **Core Data integration** for robust local storage
- **Automatic data synchronization** across views
- **Offline capability** for field use
- **Data backup and restore** options
- **Error handling** and recovery

### 📝 Routine Management
- **Create and edit routines** with custom sections and components
- **Template-based routine building** for consistency
- **Section-by-section breakdown** with skill categorization
- **Routine scoring and tracking** for performance analysis
- **Reusable routine templates** for different teams

---

## 🔧 Recent Improvements & Fixes

### ✅ Type Resolution & Build Fixes (Latest Update)
- **Fixed compilation errors** - Resolved "Cannot find type" errors in DataService
- **Improved data architecture** - Made model types consistently public across the codebase
- **Enhanced routine management** - Added comprehensive routine editing and template system
- **Better code organization** - Moved DataService to proper Services directory structure
- **Xcode project optimization** - Ensured all view files are properly included in build target

### 🆕 New Features Added
- **RoutineEditorView** - Complete routine creation and editing interface
- **SectionEditorView** - Detailed section management for routines
- **RoutinesView** - List and manage all routine templates
- **Enhanced DataService** - Improved data management with routine template support

### 🛠️ Technical Improvements
- **Public API consistency** - All model types now have proper public access modifiers
- **Better error handling** - Improved type safety and compilation reliability
- **Modular architecture** - Cleaner separation between Models, Services, and Views
- **Build optimization** - Resolved all Swift compiler type resolution issues

---

## 🏗️ Technical Architecture

### Core Components
- **SwiftUI Views**: Modern declarative UI framework
- **Core Data**: Robust data persistence layer
- **Combine**: Reactive programming for data binding
- **Async/Await**: Modern concurrency for data operations

### Data Models
- `Team`: Team information and performance metrics
- `Attempt`: Individual stunt attempts with metadata
- `RoutineTemplate`: Predefined routine structures
- `RunRecord`: Complete routine execution records
- `SkillCategory`: Categorization of cheerleading skills

### Services
- `DataService`: Centralized data management
- `CoreDataStack`: Core Data configuration and management
- Mock services for development and testing

---

## 📁 Project Structure

```
StuntTrack/
├── 📱 Models/
│   ├── Team.swift          # Team data model with stats
│   ├── Attempt.swift       # Attempt tracking model
│   └── Models.swift        # Core data models and enums
├── 🎨 Views/
│   ├── TeamListView.swift      # List of all teams
│   ├── TeamDetailView.swift    # Detailed team information
│   ├── TrackAttemptView.swift  # Log new attempts
│   ├── LeaderboardView.swift   # Team rankings
│   ├── RoutineEditorView.swift # Create and edit routines
│   ├── SectionEditorView.swift # Manage routine sections
│   ├── RoutinesView.swift      # List and manage routines
│   └── SettingsView.swift      # App settings and preferences
├── 🔧 Services/
│   └── DataService.swift       # Data management service
├── 💾 StuntTrack.xcdatamodeld/    # Core Data model
├── ⚙️ CoreDataStack.swift          # Core Data configuration
├── 🏠 ContentView.swift            # Main tab-based interface
├── 🚀 StuntTrackApp.swift         # App entry point
└── 🎨 Assets.xcassets/            # App icons and colors
```

---

## 🚀 Setup Instructions

### Prerequisites
- **Xcode 15.0+** (Latest stable version)
- **iOS 17.0+** (Modern iOS features)
- **Swift 5.9+** (Latest Swift language features)

### Installation
1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd stunt-track-routines/StuntTrack
   ```

2. **Open in Xcode**
   ```bash
   open StuntTrack.xcodeproj
   ```

3. **Configure development team**
   - Select your team in project settings
   - Ensure proper signing configuration

4. **Build and run**
   - Select target device/simulator
   - Press ⌘+R to build and run

### Core Data Setup
The app includes a pre-configured Core Data model (`StuntTrack.xcdatamodeld`) with all necessary entities:
- `CDTeam`: Team data storage
- `CDRunRecord`: Attempt and performance records
- `CDRoutineTemplate`: Routine template storage
- Additional supporting entities

---

## 📖 Usage Guide

### Adding a Team
1. **Navigate** to Teams tab
2. **Tap** the "+" button
3. **Enter** team name
4. **Tap** "Save Team"

### Logging an Attempt
1. **Go to** Track tab
2. **Select** a team
3. **Choose** attempt type (stunt, fall, bubble, etc.)
4. **Add** optional deduction and notes
5. **Tap** "Log Attempt"

### Viewing Team Details
1. **Tap** on any team in the Teams list
2. **View** comprehensive statistics
3. **See** recent attempts
4. **Monitor** performance trends

### Customizing Settings
1. **Go to** Settings tab
2. **Adjust** theme colors
3. **Set** default deduction values
4. **Configure** auto-save preferences

---

## 📊 Data Structure

### Team Metrics
- **Hit Rate**: Percentage of successful stunts
- **Total Deductions**: Cumulative penalty points
- **Attempts**: Total number of recorded attempts
- **Deductions per Attempt**: Average penalty per attempt

### Attempt Types
- **⭐ Stunt**: Successful stunt completion
- **💥 Fall**: Stunt failure or fall
- **🫧 Bubble**: Stunt bobble or instability
- **🤸 Tumble**: Tumbling touch or step
- **👆 Touch**: General touch or step
- **💩 Mess**: Other mistakes or issues

---

## 🛠️ Development Notes

### Adding New Features
1. **Extend** the appropriate data model
2. **Update** Core Data schema if needed
3. **Add** corresponding service methods
4. **Create** SwiftUI views for the feature
5. **Update** the main navigation structure

### Testing
- **Use** `MockDataService` for SwiftUI previews
- **Test** with sample data included in models
- **Verify** Core Data operations in simulator
- **Test** on multiple device sizes

### Performance Considerations
- **Core Data operations** are performed asynchronously
- **UI updates** are dispatched to the main thread
- **Large datasets** are paginated where appropriate
- **Memory management** through proper Core Data context usage

---

## 🔮 Future Enhancements

### Planned Features
- **Firebase integration** for cloud sync
- **Advanced analytics** and reporting
- **Routine template management**
- **Performance trend analysis**
- **Team comparison tools**
- **Export to various formats** (PDF, CSV)

### Technical Improvements
- **Unit tests** for data services
- **UI tests** for critical user flows
- **Performance monitoring** and optimization
- **Accessibility improvements**
- **Localization support**

---

## 🆘 Support

For technical support or feature requests, please:
- **Contact** the development team
- **Create an issue** in the project repository
- **Check** the documentation for common solutions

---

## 📄 License

© **2024 CheerForce**. All rights reserved.

---

> **Note**: This app is designed for cheerleading teams and coaches to track performance and improve training outcomes. Ensure all data is used responsibly and in accordance with team policies.

---

<div align="center">

**Made with ❤️ for the CheerForce community**

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17.0+-blue.svg)](https://developer.apple.com/ios/)
[![Xcode](https://img.shields.io/badge/Xcode-15.0+-green.svg)](https://developer.apple.com/xcode/)

</div>
