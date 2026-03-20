# AttendEase - Smart Attendance Tracking System

A comprehensive Flutter attendance application with advanced features for students and teachers.

## Features

### Student Features
- **Smart Login** - Simple email authentication
- **Subject-wise Attendance** - Track attendance per subject
- **75% Warning System** - Alert for low attendance
- **Geo-location Attendance** - Campus restriction
- **Selfie Attendance** - Photo verification
- **Analytics Dashboard** - Charts and insights

### Teacher Features
- **Teacher Mode** - Switch between student/teacher views
- **Bulk Attendance** - Mark attendance for entire class
- **Subject Management** - Track multiple subjects
- **Class Statistics** - View overall class performance

## Technologies Used

- **Flutter** - Cross-platform mobile app development
- **Dart** - Programming language
- **Google Fonts** - Typography
- **SharedPreferences** - Local data storage
- **Geolocator** - Location services
- **Camera** - Photo capture
- **FL Chart** - Data visualization
- **Permission Handler** - Device permissions

## Key Features

### Attendance Tracking
- Real-time attendance marking
- Duplicate prevention
- Subject-wise statistics
- Percentage calculations
- Low attendance warnings

### Advanced Verification
- **Geo-location**: Restrict attendance to campus area
- **Selfie**: Capture photo for verification
- **Smart Toggle**: Enable/disable features as needed

### Analytics & Insights
- **Weekly Trends**: Line charts for attendance patterns
- **Subject Performance**: Bar charts for subject comparison
- **Distribution**: Pie charts for attendance breakdown
- **Key Insights**: Best/worst subject identification

## Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio / VS Code

### Installation
1. Clone the repository
2. Run `flutter pub get`
3. Run `flutter run`

### Usage
1. **Login** with any email (contains "@") and password
2. **Student Mode**: Track personal attendance
3. **Teacher Mode**: Mark class attendance
4. **Analytics**: View insights and trends

## Screens

### Authentication
- **Login Screen**: Email/password authentication
- **Registration**: New user signup

### Student Features
- **Dashboard**: Overview with statistics
- **Attendance**: Mark daily attendance
- **Subjects**: Subject-wise tracking
- **Analytics**: Charts and insights
- **Profile**: Personal statistics

### Teacher Features
- **Teacher Panel**: Class management
- **Mark Attendance**: Bulk student marking
- **Subject Reports**: Per-subject analytics

## UI/UX

### Design Principles
- **Material Design**: Google's design system
- **Color Coding**: Visual feedback for attendance status
- **Intuitive Navigation**: Easy screen switching
- **Responsive Design**: Works on all screen sizes

### Color Scheme
- **Blue**: Primary app color
- **Green**: Good attendance (≥75%)
- **Orange**: Warning (60-74%)
- **Red**: Poor attendance (<60%)
- **Purple**: Teacher mode

## Analytics Features

### Charts
- **Line Chart**: Weekly attendance trends
- **Bar Chart**: Subject comparison
- **Pie Chart**: Attendance distribution

### Insights
- **Best Subject**: Highest attendance
- **Worst Subject**: Lowest attendance
- **Overall Percentage**: Total attendance rate
- **Recommendations**: Improvement suggestions

## Configuration

### Firebase Setup (Optional)
1. Create Firebase project
2. Add Android app
3. Download `google-services.json`
4. Place in `android/app/` folder
5. Enable Authentication and Firestore

### Geo-location Setup
- Set campus coordinates
- Configure radius (default: 500m)
- Enable location permissions

### Camera Setup
- Enable camera permissions
- Configure selfie verification
- Set image quality settings

## Platform Support

- **Android**: Full support
- **iOS**: Full support
- **Web**: Demo support
- **Desktop**: Limited support

## Use Cases

### Educational Institutions
- **Schools**: Student attendance tracking
- **Colleges**: Lecture attendance
- **Universities**: Class management

### Corporate Training
- **Employee Training**: Session tracking
- **Workshops**: Attendance monitoring
- **Meetings**: Participation tracking

## Future Enhancements

### Planned Features
- **Real-time Sync**: Cloud data synchronization
- **Offline Mode**: Local data caching
- **Notifications**: Attendance reminders
- **Reports**: PDF export functionality
- **Multi-language**: Localization support

### Technical Improvements
- **Performance**: Optimized loading times
- **Security**: Enhanced data protection
- **Scalability**: Large dataset support
- **Testing**: Comprehensive test coverage

## License

This project is open source and available under the [MIT License](LICENSE).

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## Contact

For questions and support, please open an issue in the repository.

---

**AttendEase** - Making attendance tracking smart and simple! 🎓✨
