#!/bin/bash

# Trap Ctrl+C to archive incomplete project
trap ctrl_c INT
ctrl_c() {
    echo -e "\nScript interrupted! Archiving project..."
    tar -czf "${PROJECT_DIR}_archive.tar.gz" "$PROJECT_DIR"
    rm -rf "$PROJECT_DIR"
    echo "Project archived. Exiting."
    exit 1
}

# Ask user for a project identifier
read -p "Enter project identifier: " INPUT
PROJECT_DIR="attendance_tracker_${INPUT}"

# Create project directories
echo "Creating project directories..."
mkdir -p "$PROJECT_DIR"/{Helpers,reports}

# Copy files into the project folder
echo "Copying source files..."
cp attendance_checker.py "$PROJECT_DIR/"
cp Helpers/assets.csv "$PROJECT_DIR/Helpers/"
cp Helpers/config.json "$PROJECT_DIR/Helpers/"
touch "$PROJECT_DIR/reports/reports.log"
touch "$PROJECT_DIR/image.png"

# Allow user to update thresholds
read -p "Update Warning Threshold? (default 75): " warning
warning=${warning:-75}
read -p "Update Failure Threshold? (default 50): " failure
failure=${failure:-50}

# Update config.json using sed
sed -i "s/\"warning\": [0-9]\+/\"warning\": $warning/" "$PROJECT_DIR/Helpers/config.json"
sed -i "s/\"failure\": [0-9]\+/\"failure\": $failure/" "$PROJECT_DIR/Helpers/config.json"

# Check if python3 is installed
if command -v python3 &>/dev/null; then
    echo "Python3 detected: $(python3 --version)"
else
    echo "Warning: Python3 not found!"
fi

echo "Project '$PROJECT_DIR' setup complete!"
echo "Run the attendance checker with: python3 $PROJECT_DIR/attendance_checker.py"
echo "Press Ctrl+C during setup to archive an incomplete project."

