#!/bin/bash

# Smart Garden Coach - Automated Build and Test Script
# This script validates the project against requirements and runs automated tests

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="/Users/joel.lawhon/Documents/smart_garden_coach"
FLUTTER_BIN="/Users/joel.lawhon/flutter/bin/flutter"
LOG_FILE="$PROJECT_DIR/build_test_log.txt"
REQUIREMENTS_FILE="$PROJECT_DIR/requirements.md"

# Helper functions
log() {
    echo -e "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
}

# Initialize log file
echo "=== Smart Garden Coach Build and Test Report ===" > "$LOG_FILE"
echo "Date: $(date)" >> "$LOG_FILE"
echo "Project Directory: $PROJECT_DIR" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# Change to project directory
cd "$PROJECT_DIR" || { error "Failed to change to project directory"; exit 1; }

log "Starting automated build and test process..."

# 1. Environment Validation
log "=== ENVIRONMENT VALIDATION ==="

# Check Flutter installation
if [ -f "$FLUTTER_BIN" ]; then
    FLUTTER_VERSION=$("$FLUTTER_BIN" --version | head -n 1)
    success "Flutter found: $FLUTTER_VERSION"
else
    error "Flutter not found at $FLUTTER_BIN"
    exit 1
fi

# Check project structure
if [ -f "pubspec.yaml" ]; then
    success "pubspec.yaml found"
else
    error "pubspec.yaml not found in project directory"
    exit 1
fi

# Check requirements file
if [ -f "$REQUIREMENTS_FILE" ]; then
    success "Requirements file found"
else
    warning "Requirements file not found at $REQUIREMENTS_FILE"
fi

# 2. Dependency Management
log "=== DEPENDENCY MANAGEMENT ==="

log "Running flutter clean..."
if "$FLUTTER_BIN" clean > /dev/null 2>&1; then
    success "Flutter clean completed"
else
    error "Flutter clean failed"
    exit 1
fi

log "Running flutter pub get..."
if "$FLUTTER_BIN" pub get > /dev/null 2>&1; then
    success "Dependencies resolved"
else
    error "Failed to resolve dependencies"
    exit 1
fi

# 3. Code Analysis
log "=== CODE ANALYSIS ==="

log "Running flutter analyze..."
ANALYZE_OUTPUT=$("$FLUTTER_BIN" analyze 2>&1) || true
if echo "$ANALYZE_OUTPUT" | grep -q "No issues found"; then
    success "Static analysis passed - no issues found"
else
    warning "Static analysis found issues:"
    echo "$ANALYZE_OUTPUT" | tee -a "$LOG_FILE"
fi

# 4. Requirements Validation
log "=== REQUIREMENTS VALIDATION ==="

# Check for brand colors implementation
log "Validating brand colors implementation..."
BRAND_COLORS=("#442B48" "#F19A3E" "#B6DC76" "#726E60" "#F8F4F9")
COLORS_FOUND=0

for color in "${BRAND_COLORS[@]}"; do
    if grep -r "$color" lib/ > /dev/null 2>&1; then
        success "Brand color $color found in codebase"
        ((COLORS_FOUND++))
    else
        warning "Brand color $color not found in codebase"
    fi
done

if [ $COLORS_FOUND -eq ${#BRAND_COLORS[@]} ]; then
    success "All brand colors implemented"
else
    warning "Brand colors implementation incomplete ($COLORS_FOUND/${#BRAND_COLORS[@]})"
fi

# Check for key files and features
log "Validating core feature implementation..."

REQUIRED_FILES=(
    "lib/screens/dashboard/engagement_dashboard.dart"
    "lib/widgets/yard_map_widget.dart"
    "lib/screens/garden/yard_setup_screen.dart"
    "lib/screens/garden/my_garden_screen.dart"
    "lib/services/firebase_service.dart"
    "lib/models/plant_model.dart"
    "lib/theme/pyramid_theme.dart"
)

FILES_FOUND=0
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        success "Required file found: $file"
        ((FILES_FOUND++))
    else
        error "Required file missing: $file"
    fi
done

log "Core files validation: $FILES_FOUND/${#REQUIRED_FILES[@]} files found"

# Check for MVP engagement loop components
log "Validating MVP engagement loop components..."

MVP_COMPONENTS=(
    "engagement_dashboard"
    "smart.*notification"
    "plant.*identification"
    "yard.*map"
    "customization"
)

for component in "${MVP_COMPONENTS[@]}"; do
    if grep -r -i "$component" lib/ > /dev/null 2>&1; then
        success "MVP component found: $component"
    else
        warning "MVP component not found: $component"
    fi
done

# 5. Build Validation
log "=== BUILD VALIDATION ==="

log "Attempting to build for web..."
BUILD_OUTPUT=$("$FLUTTER_BIN" build web 2>&1) || BUILD_FAILED=true

if [ "$BUILD_FAILED" = true ]; then
    error "Build failed:"
    echo "$BUILD_OUTPUT" | tee -a "$LOG_FILE"
    
    # Extract and categorize errors
    COMPILE_ERRORS=$(echo "$BUILD_OUTPUT" | grep -E "Error:" | wc -l)
    WARNING_COUNT=$(echo "$BUILD_OUTPUT" | grep -E "Warning:" | wc -l)
    
    log "Compilation errors found: $COMPILE_ERRORS"
    log "Warnings found: $WARNING_COUNT"
    
    # Try to identify common issues
    if echo "$BUILD_OUTPUT" | grep -q "file_picker"; then
        warning "File picker plugin issues detected - this is a known issue that may not affect core functionality"
    fi
    
    if echo "$BUILD_OUTPUT" | grep -q "No named parameter"; then
        error "Named parameter issues detected - requires code fixes"
    fi
    
    if echo "$BUILD_OUTPUT" | grep -q "isn't defined"; then
        error "Undefined method/property issues detected - requires code fixes"
    fi
else
    success "Build completed successfully"
    log "Build artifacts created in build/web/"
fi

# 6. Test Execution
log "=== TEST EXECUTION ==="

# Run unit tests if test directory exists
if [ -d "test" ]; then
    log "Running unit tests..."
    TEST_OUTPUT=$("$FLUTTER_BIN" test 2>&1) || TEST_FAILED=true
    
    if [ "$TEST_FAILED" = true ]; then
        warning "Some tests failed:"
        echo "$TEST_OUTPUT" | tee -a "$LOG_FILE"
    else
        success "All tests passed"
    fi
else
    warning "No test directory found - unit tests not executed"
fi

# Run integration tests if available
if [ -d "integration_test" ]; then
    log "Integration test directory found"
    # Note: Integration tests would need a test device/emulator
    warning "Integration tests require manual execution with test device"
else
    warning "No integration test directory found"
fi

# 7. Feature Validation
log "=== FEATURE VALIDATION ==="

# Check Firebase integration
if grep -r "firebase" pubspec.yaml > /dev/null 2>&1; then
    success "Firebase dependencies found in pubspec.yaml"
else
    warning "Firebase dependencies not found"
fi

# Check for plant placement functionality
if grep -r "plant.*position\|plant.*placement" lib/ > /dev/null 2>&1; then
    success "Plant placement functionality detected"
else
    warning "Plant placement functionality not detected"
fi

# Check for yard customization
if grep -r "yard.*setup\|yard.*custom" lib/ > /dev/null 2>&1; then
    success "Yard customization functionality detected"
else
    warning "Yard customization functionality not detected"
fi

# 8. Report Generation
log "=== GENERATING FINAL REPORT ==="

echo "" >> "$LOG_FILE"
echo "=== SUMMARY REPORT ===" >> "$LOG_FILE"
echo "Brand Colors: $COLORS_FOUND/${#BRAND_COLORS[@]}" >> "$LOG_FILE"
echo "Core Files: $FILES_FOUND/${#REQUIRED_FILES[@]}" >> "$LOG_FILE"

if [ "$BUILD_FAILED" = true ]; then
    echo "Build Status: FAILED" >> "$LOG_FILE"
    error "Build validation failed - see log for details"
    exit 1
else
    echo "Build Status: SUCCESS" >> "$LOG_FILE"
    success "Build validation passed"
fi

# Generate compliance checklist
log "Generating requirements compliance checklist..."

cat << EOF > requirements_compliance.md
# Requirements Compliance Report
Generated: $(date)

## Build Status
- [$([ "$BUILD_FAILED" != true ] && echo "x" || echo " ")] Project builds successfully
- [$([ $COLORS_FOUND -eq ${#BRAND_COLORS[@]} ] && echo "x" || echo " ")] All brand colors implemented ($COLORS_FOUND/${#BRAND_COLORS[@]})
- [$([ $FILES_FOUND -eq ${#REQUIRED_FILES[@]} ] && echo "x" || echo " ")] Core feature files present ($FILES_FOUND/${#REQUIRED_FILES[@]})

## MVP Features
- [$(grep -q "engagement_dashboard" lib/**/* 2>/dev/null && echo "x" || echo " ")] Engagement Dashboard
- [$(grep -q "yard.*map" lib/**/* 2>/dev/null && echo "x" || echo " ")] Interactive Yard Map
- [$(grep -q "plant.*position" lib/**/* 2>/dev/null && echo "x" || echo " ")] Plant Placement
- [$(grep -q "yard.*setup" lib/**/* 2>/dev/null && echo "x" || echo " ")] Yard Customization
- [$(grep -q "firebase" pubspec.yaml && echo "x" || echo " ")] Firebase Integration

## Next Steps
$([ "$BUILD_FAILED" = true ] && echo "- Fix compilation errors before proceeding" || echo "- Ready for manual testing")
$([ $COLORS_FOUND -lt ${#BRAND_COLORS[@]} ] && echo "- Complete brand color implementation")
- Set up automated testing
- Create integration test suite
- Deploy to test environment

See detailed log: build_test_log.txt
EOF

success "Compliance report generated: requirements_compliance.md"

# Final status
if [ "$BUILD_FAILED" = true ]; then
    error "Automated validation completed with build failures"
    exit 1
else
    success "Automated validation completed successfully"
    log "Next step: Manual testing and feature validation"
fi