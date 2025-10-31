# 🌱 How to Access and Test Your Smart Garden Coach App

## 🚀 Quick Start

Your app is currently running! Access it at:
**http://localhost:8080**

## 📱 Testing the App

### 1. **Access the App**
   - Open your web browser
   - Navigate to: `http://localhost:8080`
   - The app should load with the branded welcome screen

### 2. **Core Features to Test**

#### **🎨 Brand Colors (100% Implemented)**
Look for these Pyramid brand colors throughout the app:
- **Deep Plum**: #442B48 (primary buttons, headers)
- **Tangerine**: #F19A3E (accents, CTAs)
- **Sage Green**: #B6DC76 (success states, plant indicators)
- **Stone**: #726E60 (secondary text)
- **Off-White**: #F8F4F9 (backgrounds)

#### **🏠 MVP Engagement Loop**
Test each component of the 4-part engagement loop:

1. **Plant Identification & Onboarding**
   - Click "Get Started" on welcome screen
   - Upload a plant photo (or skip)
   - Set up your yard dimensions
   - Complete the onboarding flow

2. **Continuous Engagement Dashboard**
   - View your plant dashboard
   - Check watering schedules
   - See care reminders
   - Monitor plant health status

3. **Feature Discovery**
   - Explore the interactive yard map
   - Try adding plants to your yard
   - Use plant search functionality
   - Check out plant care insights

4. **Progress Tracking & Gamification**
   - View your plant collection
   - Check completion metrics
   - See streak counters (if implemented)

#### **🗺️ Interactive Yard Map**
- Navigate to "My Garden" section
- Click "Customize Yard" button
- Drag and drop plants onto the yard grid
- Test plant placement validation
- Try the yard dimension controls

#### **🔍 Plant Features**
- Search for plants in the plant library
- View detailed plant information
- Add plants to your collection
- Edit plant details

#### **📸 Photo Upload**
- Test the photo upload functionality
- Try the plant identification feature
- Upload receipts (if available)

### 3. **Firebase Integration**
Currently connected to Firebase with user ID: `d0YCjbBvnoNCMf7VHyoNTOc1xMD3`

Features using Firebase:
- ✅ User Authentication
- ✅ Plant data storage
- ✅ Real-time updates
- ✅ File uploads (images)

## 🛠️ Development Commands

### Running the App
```bash
cd /Users/joel.lawhon/Documents/smart_garden_coach
/Users/joel.lawhon/flutter/bin/flutter run -d chrome --web-port=8080
```

### Hot Reload (while app is running)
Press `r` in the terminal to hot reload changes

### Hot Restart (while app is running)
Press `R` in the terminal to hot restart the app

### Stop the App
Press `q` in the terminal to quit

### View Flutter DevTools
Open in browser: http://127.0.0.1:9100?uri=http://127.0.0.1:50662/TRG4rq1a4js=

## 🧪 Running Automated Tests

### Full Test Suite
```bash
cd /Users/joel.lawhon/Documents/smart_garden_coach
export PATH="$PATH:/Users/joel.lawhon/flutter/bin"
./build_and_test.sh
```

### Unit Tests Only
```bash
flutter test
```

### View Test Report
```bash
./generate_dashboard.sh
# Opens HTML dashboard with compliance metrics
```

## 📊 Current App Status

### ✅ What's Working
- **Brand Implementation**: 100% compliance with all colors
- **MVP Features**: All core files present and detected
- **Firebase**: Connected and storing data
- **Build**: Successfully compiles and runs
- **Navigation**: All main screens accessible

### 🔄 In Development
- Widget tests need Firebase mock improvements
- Some plant placement interactions may need refinement
- Push notifications setup pending

## 🐛 Troubleshooting

### App won't start?
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run -d chrome --web-port=8080
```

### Port already in use?
```bash
# Use a different port
flutter run -d chrome --web-port=8081
```

### Firebase errors?
Check the Firebase configuration in:
- `/Users/joel.lawhon/Documents/smart_garden_coach/lib/main.dart`
- Ensure Firebase is initialized before app starts

### Performance issues?
```bash
# Run in release mode for better performance
flutter run -d chrome --release --web-port=8080
```

## 📝 Testing Checklist

Use this checklist to systematically test all features:

- [ ] App loads successfully
- [ ] Welcome screen displays with brand colors
- [ ] Can navigate to all main screens
- [ ] Can create/login to account
- [ ] Can upload plant photo
- [ ] Can set up yard dimensions
- [ ] Can view dashboard with plants
- [ ] Can search for plants
- [ ] Can add plants to collection
- [ ] Interactive yard map loads
- [ ] Can place plants on yard map
- [ ] Can customize yard layout
- [ ] Plant details display correctly
- [ ] Firebase data persists after refresh
- [ ] Responsive on different screen sizes
- [ ] All buttons and interactions work

## 🎯 Key User Flows to Test

### Flow 1: New User Onboarding
1. Open app → Welcome screen
2. Click "Get Started"
3. Upload plant photo (or skip)
4. Set yard dimensions
5. Complete profile
6. Land on dashboard

### Flow 2: Add Plant to Garden
1. Go to "My Garden"
2. Click "Add Plant"
3. Search for plant
4. Select plant
5. Place on yard map
6. Verify plant appears

### Flow 3: View Plant Care
1. Navigate to dashboard
2. Click on a plant
3. View care details
4. Check watering schedule
5. Mark care task complete

## 📈 Monitoring

While the app runs, watch the terminal output for:
- Firebase connection logs
- User authentication status
- Plant data queries
- Any errors or warnings

Current connection status visible in terminal shows:
- ✅ Connected to Firebase
- ✅ User authenticated
- ✅ Plant queries working
- ✅ Real-time updates active

## 💡 Tips for Testing

1. **Use Chrome DevTools** (F12) to:
   - Check console for errors
   - Inspect network requests
   - Test responsive layouts
   - Monitor performance

2. **Test Different Scenarios**:
   - New user vs returning user
   - Empty garden vs populated garden
   - Slow network conditions
   - Different screen sizes

3. **Look for Brand Consistency**:
   - All buttons use Pyramid colors
   - Typography matches brand
   - Spacing and layout feel cohesive

4. **Validate Data Persistence**:
   - Add plants, refresh page
   - Check if data is still there
   - Test logout/login flow

## 🌐 Browser Access

Your app is live at: **http://localhost:8080**

Happy testing! 🌱🎉
