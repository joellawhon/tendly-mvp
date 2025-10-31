#!/bin/bash

# Smart Garden Coach - Compliance Dashboard Generator
# Generates comprehensive reports on requirement compliance and project health

set -e

# Configuration
PROJECT_DIR="/Users/joel.lawhon/Documents/smart_garden_coach"
REPORT_DIR="$PROJECT_DIR/reports"
TIMESTAMP=$(date '+%Y-%m-%d_%H-%M-%S')
REPORT_FILE="$REPORT_DIR/compliance_dashboard_$TIMESTAMP.html"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Helper functions
log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Create reports directory
mkdir -p "$REPORT_DIR"

log "Generating Smart Garden Coach Compliance Dashboard..."

# Start HTML report
cat << EOF > "$REPORT_FILE"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Smart Garden Coach - Compliance Dashboard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { 
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
            line-height: 1.6;
            color: #333;
            background: #f8f4f9;
        }
        .header {
            background: linear-gradient(135deg, #442B48, #726E60);
            color: white;
            padding: 2rem 0;
            text-align: center;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 1rem;
        }
        .dashboard {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 2rem;
            margin: 2rem 0;
        }
        .card {
            background: white;
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            border: 1px solid #e1e5e9;
        }
        .card h3 {
            color: #442B48;
            margin-bottom: 1rem;
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }
        .status-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(150px, 1fr));
            gap: 1rem;
            margin: 1rem 0;
        }
        .status-item {
            text-align: center;
            padding: 1rem;
            border-radius: 8px;
        }
        .status-success { background: #d4edda; color: #155724; }
        .status-warning { background: #fff3cd; color: #856404; }
        .status-error { background: #f8d7da; color: #721c24; }
        .progress-bar {
            width: 100%;
            height: 20px;
            background: #e9ecef;
            border-radius: 10px;
            overflow: hidden;
            margin: 0.5rem 0;
        }
        .progress-fill {
            height: 100%;
            background: linear-gradient(90deg, #B6DC76, #F19A3E);
            transition: width 0.3s ease;
        }
        .checklist {
            list-style: none;
        }
        .checklist li {
            padding: 0.5rem 0;
            border-bottom: 1px solid #eee;
        }
        .checklist li:before {
            content: "✅";
            margin-right: 0.5rem;
        }
        .checklist li.incomplete:before {
            content: "❌";
        }
        .checklist li.partial:before {
            content: "⚠️";
        }
        .metrics {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 1rem;
        }
        .metric {
            text-align: center;
            padding: 1rem;
            background: #f8f9fa;
            border-radius: 8px;
            border-left: 4px solid #B6DC76;
        }
        .metric-value {
            font-size: 2rem;
            font-weight: bold;
            color: #442B48;
        }
        .metric-label {
            font-size: 0.9rem;
            color: #666;
        }
        .recommendations {
            background: #e7f3ff;
            border-left: 4px solid #0066cc;
            padding: 1rem;
            margin: 1rem 0;
        }
        .footer {
            text-align: center;
            padding: 2rem;
            color: #666;
            border-top: 1px solid #eee;
        }
        @media (max-width: 768px) {
            .dashboard { grid-template-columns: 1fr; }
            .status-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <div class="header">
        <div class="container">
            <h1>🌱 Smart Garden Coach</h1>
            <h2>Requirements Compliance Dashboard</h2>
            <p>Generated: $(date)</p>
        </div>
    </div>

    <div class="container">
EOF

# Get project statistics
cd "$PROJECT_DIR" || exit 1

# Count files and features
DART_FILES=$(find lib -name "*.dart" | wc -l)
TEST_FILES=$(find test -name "*.dart" | wc -l)
TOTAL_LINES=$(find lib -name "*.dart" -exec wc -l {} + | tail -1 | awk '{print $1}')

# Check brand colors
BRAND_COLORS=("#442B48" "#F19A3E" "#B6DC76" "#726E60" "#F8F4F9")
COLORS_FOUND=0
for color in "${BRAND_COLORS[@]}"; do
    if grep -r "$color" lib/ > /dev/null 2>&1; then
        ((COLORS_FOUND++))
    fi
done
COLOR_COMPLIANCE=$((COLORS_FOUND * 100 / ${#BRAND_COLORS[@]}))

# Check required files
REQUIRED_FILES=(
    "lib/screens/dashboard/engagement_dashboard.dart"
    "lib/widgets/yard_map_widget.dart"
    "lib/screens/garden/yard_setup_screen.dart"
    "lib/services/firebase_service.dart"
    "lib/models/plant_model.dart"
    "lib/theme/pyramid_theme.dart"
)
FILES_FOUND=0
for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        ((FILES_FOUND++))
    fi
done
FILE_COMPLIANCE=$((FILES_FOUND * 100 / ${#REQUIRED_FILES[@]}))

# Calculate overall compliance
OVERALL_COMPLIANCE=$(((COLOR_COMPLIANCE + FILE_COMPLIANCE) / 2))

# Add dashboard content to HTML
cat << EOF >> "$REPORT_FILE"
        <div class="dashboard">
            <!-- Project Overview -->
            <div class="card">
                <h3>📊 Project Overview</h3>
                <div class="metrics">
                    <div class="metric">
                        <div class="metric-value">$DART_FILES</div>
                        <div class="metric-label">Dart Files</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">$TEST_FILES</div>
                        <div class="metric-label">Test Files</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">$TOTAL_LINES</div>
                        <div class="metric-label">Lines of Code</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">$OVERALL_COMPLIANCE%</div>
                        <div class="metric-label">Compliance</div>
                    </div>
                </div>
            </div>

            <!-- Brand Implementation -->
            <div class="card">
                <h3>🎨 Brand Implementation</h3>
                <div class="progress-bar">
                    <div class="progress-fill" style="width: ${COLOR_COMPLIANCE}%"></div>
                </div>
                <p><strong>${COLOR_COMPLIANCE}%</strong> brand colors implemented (${COLORS_FOUND}/${#BRAND_COLORS[@]})</p>
                <ul class="checklist">
EOF

# Add brand color checklist
for color in "${BRAND_COLORS[@]}"; do
    if grep -r "$color" lib/ > /dev/null 2>&1; then
        echo "                    <li>Brand color $color implemented</li>" >> "$REPORT_FILE"
    else
        echo "                    <li class=\"incomplete\">Brand color $color missing</li>" >> "$REPORT_FILE"
    fi
done

cat << EOF >> "$REPORT_FILE"
                </ul>
            </div>

            <!-- MVP Features -->
            <div class="card">
                <h3>🚀 MVP Features</h3>
                <div class="progress-bar">
                    <div class="progress-fill" style="width: ${FILE_COMPLIANCE}%"></div>
                </div>
                <p><strong>${FILE_COMPLIANCE}%</strong> core features implemented (${FILES_FOUND}/${#REQUIRED_FILES[@]})</p>
                <ul class="checklist">
EOF

# Add feature checklist
for file in "${REQUIRED_FILES[@]}"; do
    feature_name=$(basename "$file" .dart | sed 's/_/ /g' | sed 's/\b\w/\U&/g')
    if [ -f "$file" ]; then
        echo "                    <li>$feature_name</li>" >> "$REPORT_FILE"
    else
        echo "                    <li class=\"incomplete\">$feature_name missing</li>" >> "$REPORT_FILE"
    fi
done

# Check MVP components
MVP_COMPONENTS=(
    "engagement.*dashboard"
    "plant.*identification"
    "yard.*map"
    "customization"
    "notification"
)

cat << EOF >> "$REPORT_FILE"
                </ul>
                <h4>MVP Engagement Loop Components:</h4>
                <ul class="checklist">
EOF

for component in "${MVP_COMPONENTS[@]}"; do
    component_name=$(echo "$component" | sed 's/\.\*/ /g' | sed 's/\b\w/\U&/g')
    if grep -r -i "$component" lib/ > /dev/null 2>&1; then
        echo "                    <li>$component_name detected</li>" >> "$REPORT_FILE"
    else
        echo "                    <li class=\"incomplete\">$component_name not found</li>" >> "$REPORT_FILE"
    fi
done

# Build status check
BUILD_STATUS="unknown"
if [ -f "build_test_log.txt" ]; then
    if grep -q "Build Status: SUCCESS" build_test_log.txt; then
        BUILD_STATUS="success"
    elif grep -q "Build Status: FAILED" build_test_log.txt; then
        BUILD_STATUS="failed"
    fi
fi

cat << EOF >> "$REPORT_FILE"
                </ul>
            </div>

            <!-- Build & Test Status -->
            <div class="card">
                <h3>🔧 Build & Test Status</h3>
                <div class="status-grid">
                    <div class="status-item status-$([ "$BUILD_STATUS" = "success" ] && echo "success" || echo "error")">
                        <strong>Build Status</strong><br>
                        $([ "$BUILD_STATUS" = "success" ] && echo "✅ Passing" || echo "❌ Failed")
                    </div>
                    <div class="status-item status-$([ -d "test" ] && echo "success" || echo "warning")">
                        <strong>Unit Tests</strong><br>
                        $([ -d "test" ] && echo "✅ $TEST_FILES tests" || echo "⚠️ No tests")
                    </div>
                    <div class="status-item status-$([ -d "integration_test" ] && echo "success" || echo "warning")">
                        <strong>Integration Tests</strong><br>
                        $([ -d "integration_test" ] && echo "✅ Available" || echo "⚠️ Missing")
                    </div>
                    <div class="status-item status-$(grep -q "firebase" pubspec.yaml && echo "success" || echo "warning")">
                        <strong>Firebase</strong><br>
                        $(grep -q "firebase" pubspec.yaml && echo "✅ Configured" || echo "⚠️ Not found")
                    </div>
                </div>

                <!-- Recent Test Results -->
                <h4>Recent Test Results:</h4>
EOF

if [ -f "build_test_log.txt" ]; then
    echo "                <pre style=\"background: #f8f9fa; padding: 1rem; border-radius: 4px; overflow-x: auto; font-size: 0.9rem;\">" >> "$REPORT_FILE"
    tail -20 build_test_log.txt | grep -E "\[(SUCCESS|ERROR|WARNING)\]" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' >> "$REPORT_FILE"
    echo "                </pre>" >> "$REPORT_FILE"
else
    echo "                <p><em>No recent test results available. Run ./build_and_test.sh to generate results.</em></p>" >> "$REPORT_FILE"
fi

cat << EOF >> "$REPORT_FILE"
            </div>

            <!-- Requirements Compliance -->
            <div class="card">
                <h3>📋 Requirements Compliance</h3>
EOF

if [ -f "requirements_compliance.md" ]; then
    # Convert markdown to HTML (basic conversion)
    echo "                <div style=\"background: #f8f9fa; padding: 1rem; border-radius: 4px;\">" >> "$REPORT_FILE"
    cat requirements_compliance.md | sed 's/^# /\<h4\>/g; s/^## /\<h5\>/g; s/^- \[x\]/✅/g; s/^- \[ \]/❌/g; s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' | sed 's/$/\<br\>/g' >> "$REPORT_FILE"
    echo "                </div>" >> "$REPORT_FILE"
else
    echo "                <p><em>No compliance report available. Run ./build_and_test.sh to generate report.</em></p>" >> "$REPORT_FILE"
fi

# Add recommendations
cat << EOF >> "$REPORT_FILE"
            </div>

            <!-- Recommendations -->
            <div class="card">
                <h3>💡 Recommendations</h3>
                <div class="recommendations">
                    <h4>Priority Actions:</h4>
                    <ul>
EOF

# Generate recommendations based on compliance
if [ $COLOR_COMPLIANCE -lt 100 ]; then
    echo "                        <li>Complete brand color implementation (missing $((5 - COLORS_FOUND)) colors)</li>" >> "$REPORT_FILE"
fi

if [ $FILE_COMPLIANCE -lt 100 ]; then
    echo "                        <li>Implement missing MVP features ($((${#REQUIRED_FILES[@]} - FILES_FOUND)) files needed)</li>" >> "$REPORT_FILE"
fi

if [ "$BUILD_STATUS" != "success" ]; then
    echo "                        <li>Fix build errors - see test log for details</li>" >> "$REPORT_FILE"
fi

if [ ! -d "integration_test" ] || [ ! -f "integration_test/app_test.dart" ]; then
    echo "                        <li>Set up integration testing with Firebase Test Lab</li>" >> "$REPORT_FILE"
fi

cat << EOF >> "$REPORT_FILE"
                        <li>Review weekly engagement metrics and user feedback</li>
                        <li>Conduct usability testing with target users</li>
                        <li>Monitor app performance and optimize if needed</li>
                    </ul>

                    <h4>Next Sprint Goals:</h4>
                    <ul>
                        <li>Achieve 100% brand color compliance</li>
                        <li>Complete all MVP engagement loop features</li>
                        <li>Establish automated CI/CD pipeline</li>
                        <li>Implement comprehensive error handling</li>
                        <li>Add accessibility features</li>
                    </ul>
                </div>
            </div>

            <!-- Success Metrics -->
            <div class="card">
                <h3>📈 Success Metrics (Targets)</h3>
                <div class="metrics">
                    <div class="metric">
                        <div class="metric-value">40%</div>
                        <div class="metric-label">Target Retention</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">3+</div>
                        <div class="metric-label">Weekly Sessions</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">&lt;2s</div>
                        <div class="metric-label">Page Load Time</div>
                    </div>
                    <div class="metric">
                        <div class="metric-value">4.0+</div>
                        <div class="metric-label">App Store Rating</div>
                    </div>
                </div>
                <p><em>Note: Actual metrics tracking requires analytics implementation and user testing.</em></p>
            </div>
        </div>

        <div class="footer">
            <div class="container">
                <p>Smart Garden Coach - MVP Requirements Compliance Dashboard</p>
                <p>Generated: $(date) | Overall Compliance: <strong>$OVERALL_COMPLIANCE%</strong></p>
                <p>🌱 Building the future of garden management, one feature at a time.</p>
            </div>
        </div>
    </div>
</body>
</html>
EOF

success "Compliance dashboard generated: $REPORT_FILE"

# Generate summary for terminal
echo ""
echo "=================================="
echo "  COMPLIANCE DASHBOARD SUMMARY"
echo "=================================="
echo "📊 Overall Compliance: $OVERALL_COMPLIANCE%"
echo "🎨 Brand Colors: $COLOR_COMPLIANCE% ($COLORS_FOUND/${#BRAND_COLORS[@]})"
echo "🚀 MVP Features: $FILE_COMPLIANCE% ($FILES_FOUND/${#REQUIRED_FILES[@]})"
echo "🔧 Build Status: $BUILD_STATUS"
echo ""
echo "📋 Generated Reports:"
echo "   - HTML Dashboard: $REPORT_FILE"
if [ -f "requirements_compliance.md" ]; then
    echo "   - Compliance Report: requirements_compliance.md"
fi
if [ -f "build_test_log.txt" ]; then
    echo "   - Test Log: build_test_log.txt"
fi
echo ""

# Open dashboard in browser (macOS)
if command -v open > /dev/null 2>&1; then
    log "Opening dashboard in browser..."
    open "$REPORT_FILE"
fi

log "Compliance dashboard generation complete!"
EOF