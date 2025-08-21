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
- **Team roster management** with athlete tracking

### 👥 Athlete Management
- **Comprehensive athlete profiles** with positions (base, flyer, backspot, frontspot, tumbler, jumper, dancer)
- **Athlete assignment to deductions** for accountability tracking
- **Individual athlete statistics** and performance metrics
- **Team roster views** with search and filtering
- **Athlete position tracking** with visual indicators

### 📊 Advanced Attempt Tracking
- **Smart run thru selection** with automatic skill category inclusion:
  - **Full Out**: Complete routine with all skill categories
  - **Tumble Full Out**: All tumbling passes in routine
  - **Stunt Full Out**: All stunts, lifts, pyramids, and tosses
  - **Section Practice**: Manual selection of specific routine sections
- **Automatic attempt calculation** based on routine template data
- **Real-time skill count updates** as sections are selected
- **Enhanced attempt categorization** with detailed metadata

### 🚨 Enhanced Deduction System
- **Comprehensive deduction types** with standardized values:
  - **Building Deductions**: Bobble (-0.25), Fall (-0.75), Major Fall (-1.25)
  - **Athlete Deductions**: Fall (-0.15), Major Fall (-0.25)
  - **Skill Deductions**: Missed Skill (-0.5)
- **Athlete assignment to deductions** for individual accountability
- **Custom deduction amounts** with override capabilities
- **Deduction notes and documentation** for coaching feedback
- **Real-time total deduction calculation** and display

### 📝 Routine Management
- **Create and edit routines** with custom sections and components
- **Template-based routine building** for consistency
- **Section-by-section breakdown** with skill categorization
- **Routine scoring and tracking** for performance analysis
- **Reusable routine templates** for different teams
- **Skill category support**: Stunts, Tumbling, Jumps, Dance, Pyramids, Tosses, Lifts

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

---

## 🔧 Recent Improvements & Fixes

### ✅ Latest Update: TrackAttemptView Complete Overhaul & Bug Fixes
- **Fixed broken TrackAttemptView** - Resolved all compilation errors and missing view sections
- **Added comprehensive view sections** - Team selection, run thru type selection, routine section selection, and attempt tracking
- **Implemented intelligent attempt calculation** - Automatic skill counting based on selected run thru type and routine sections
- **Enhanced UI organization** - Clean, modular structure with proper computed properties for each section
- **Fixed duplicate struct definitions** - Removed malformed and duplicate RunThruTypeButton implementations
- **Corrected property references** - Fixed `includedSkillCategories` to use proper `includedComponentCategories`
- **Added missing parameters** - Fixed TeamPickerView calls with required teams parameter
- **Improved code maintainability** - Better separation of concerns and cleaner architecture

### ✅ Major Enhancement: Advanced Tracking System
- **Enhanced TrackAttemptView** with intelligent run thru selection and automatic skill calculation
- **Athlete management system** with comprehensive roster tracking and position management
- **Advanced deduction system** with athlete assignment and standardized deduction types
- **Smart attempt calculation** based on routine template data and selected sections
- **Improved UI/UX** with better visual feedback and organization
- **Team roster management** with athlete addition, editing, and position tracking

### ✅ Type Resolution & Build Fixes
- **Fixed compilation errors** - Resolved "Cannot find type" errors in DataService
- **Improved data architecture** - Made model types consistently public across the codebase
- **Enhanced routine management** - Added comprehensive routine editing and template system
- **Better code organization** - Moved DataService to proper Services directory structure
- **Xcode project optimization** - Ensured all view files are properly included in build target

### 🆕 New Features Added
- **TeamRosterView** - Complete athlete management interface
- **RoutineEditorView** - Complete routine creation and editing interface
- **SectionEditorView** - Detailed section management for routines
- **RoutinesView** - List and manage all routine templates
- **Enhanced DataService** - Improved data management with athlete and routine template support

### 🛠️ Technical Improvements
- **Public API consistency** - All model types now have proper public access modifiers
- **Better error handling** - Improved type safety and compilation reliability
- **Modular architecture** - Cleaner separation between Models, Services, and Views
- **Build optimization** - Resolved all Swift compiler type resolution issues
- **Enhanced data models** - Added athlete tracking, improved deduction system, and routine management

---

## 🏗️ Technical Architecture

### Core Components
- **SwiftUI Views**: Modern declarative UI framework
- **Core Data**: Robust data persistence layer
- **Combine**: Reactive programming for data binding
- **Async/Await**: Modern concurrency for data operations

### Data Models
- `Team`: Team information, performance metrics, and athlete roster
- `Athlete`: Individual athlete profiles with positions and team association
- `Attempt`: Individual stunt attempts with metadata and athlete tracking
- `RoutineTemplate`: Predefined routine structures with skill categorization
- `RunRecord`: Complete routine execution records
- `SkillCategory`: Comprehensive categorization of cheerleading skills
- `DeductionType`: Standardized deduction categories with values
- `DeductionEntry`: Individual deductions with athlete assignment

### Services
- `DataService`: Centralized data management with athlete and routine support
- `CoreDataStack`: Core Data configuration and management
- Mock services for development and testing

---

## 📁 Project Structure

```
StuntTrack/
├── 📱 Models/
│   ├── Team.swift          # Team data model with stats and athlete roster
│   ├── Attempt.swift       # Attempt tracking model with enhanced metadata
│   └── Models.swift        # Core data models, enums, and athlete definitions
├── 🎨 Views/
│   ├── TeamListView.swift      # List of all teams
│   ├── TeamDetailView.swift    # Detailed team information with roster preview
│   ├── TeamRosterView.swift    # Complete athlete management interface
│   ├── TrackAttemptView.swift  # Advanced attempt logging with smart selection
│   ├── LeaderboardView.swift   # Team rankings
│   ├── RoutineEditorView.swift # Create and edit routines
│   ├── SectionEditorView.swift # Manage routine sections
│   ├── RoutinesView.swift      # List and manage routines
│   └── SettingsView.swift      # App settings and preferences
├── 🔧 Services/
│   └── DataService.swift       # Enhanced data management service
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
- `CDTeam`: Team data storage with athlete relationships
- `CDRunRecord`: Attempt and performance records
- `CDRoutineTemplate`: Routine template storage
- Additional supporting entities for athlete and deduction tracking

---

## 📖 Usage Guide

### Adding a Team
1. **Navigate** to Teams tab
2. **Tap** the "+" button
3. **Enter** team name
4. **Tap** "Save Team"

### Managing Team Roster
1. **Go to** Teams tab and select a team
2. **Tap** "View All" in the Roster section
3. **Add athletes** with positions and numbers
4. **Edit athlete information** as needed
5. **Track individual athlete performance** and deductions

### Logging an Advanced Attempt
1. **Go to** Track tab
2. **Select** a team
3. **Choose run thru type**:
   - **Full Out**: Complete routine
   - **Tumble Full Out**: All tumbling skills
   - **Stunt Full Out**: All stunts and lifts
   - **Section Practice**: Select specific sections
4. **View automatic attempt calculation** based on routine data
5. **Add deductions** with athlete assignment
6. **Add** optional notes
7. **Tap** "Log Attempt"

### Adding Deductions with Athlete Tracking
1. **In Track Attempt View**, tap "Add Deduction"
2. **Select deduction type** from standardized categories
3. **Adjust amount** if needed (defaults provided)
4. **Assign athletes** involved in the deduction
5. **Add notes** for coaching feedback
6. **Save deduction** to the attempt

### Viewing Team Details
1. **Tap** on any team in the Teams list
2. **View** comprehensive statistics and roster
3. **See** recent attempts and performance trends
4. **Monitor** athlete-specific performance data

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
- **Athlete Count**: Number of athletes on roster

### Athlete Information
- **Position**: Base, Flyer, Backspot, Frontspot, Tumbler, Jumper, Dancer
- **Performance Tracking**: Individual attempt and deduction statistics
- **Team Association**: Direct link to team for data integrity

### Attempt Types
- **⭐ Stunt**: Successful stunt completion
- **💥 Fall**: Stunt failure or fall
- **🫧 Bubble**: Stunt bobble or instability
- **🤸 Tumble**: Tumbling touch or step
- **👆 Touch**: General touch or step
- **💩 Mess**: Other mistakes or issues

### Deduction Categories
- **🏗️ Building**: Bobble (-0.25), Fall (-0.75), Major Fall (-1.25)
- **👤 Athlete**: Fall (-0.15), Major Fall (-0.25)
- **🎯 Skill**: Missed Skill (-0.5)

### Skill Categories
- **⭐ Stunts**: Stunt performance and execution
- **🤸 Tumbling**: Tumbling passes and skills
- **💫 Jumps**: Jump sequences and execution
- **💃 Dance**: Dance elements and choreography
- **🔺 Pyramids**: Pyramid building and execution
- **⬆️ Tosses**: Toss skills and execution
- **💪 Lifts**: Lift skills and execution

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
- **Individual athlete performance** dashboards
- **Routine template sharing** between teams
- **Performance trend analysis** with charts
- **Team comparison tools** and benchmarking
- **Export to various formats** (PDF, CSV)
- **Video integration** for attempt documentation

### Technical Improvements
- **Unit tests** for data services
- **UI tests** for critical user flows
- **Performance monitoring** and optimization
- **Accessibility improvements**
- **Localization support**
- **Offline-first architecture** improvements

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

> **Note**: This app is designed for cheerleading teams and coaches to track performance and improve training outcomes. The enhanced athlete tracking and deduction system provides comprehensive accountability and performance analysis. Ensure all data is used responsibly and in accordance with team policies.

---

<div align="center">

**Made with ❤️ for the CheerForce community**

[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17.0+-blue.svg)](https://developer.apple.com/ios/)
[![Xcode](https://img.shields.io/badge/Xcode-15.0+-green.svg)](https://developer.apple.com/xcode/)

</div>
