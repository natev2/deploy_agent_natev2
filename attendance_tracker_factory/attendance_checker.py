import csv
import json
import os
from datetime import datetime

def run_attendance_check():
    # 1. Load configuration
    with open("Helpers/config.json", "r") as f:
        config = json.load(f)

    report_path = "reports/reports.log"

    # 2. Archive old report if it exists
    if os.path.exists(report_path):
        timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
        os.rename(report_path, f"reports/reports_{timestamp}.log.archive")

    # 3. Process Data
    with open("Helpers/assets.csv", "r") as csv_file, open(report_path, "w") as report:
        reader = csv.DictReader(csv_file)
        total_sessions = config["total_sessions"]
        warning = config["thresholds"]["warning"]
        failure = config["thresholds"]["failure"]

        report.write(f"--- Attendance Report Run: {datetime.now()} ---\n")

        for row in reader:
            name = row["Names"]
            email = row["Email"]
            attended = int(row["Attendance Count"])
            attendance_pct = (attended / total_sessions) * 100
            message = ""

            if attendance_pct < failure:
                message = f"URGENT: {name}, your attendance is {attendance_pct:.1f}%. You will fail this class."
            elif attendance_pct < warning:
                message = f"WARNING: {name}, your attendance is {attendance_pct:.1f}%. Please be careful."

            if message:
                if config["run_mode"] == "live":
                    report.write(f"[{datetime.now()}] ALERT SENT TO {email}: {message}\n")
                    print(f"Logged alert for {name}")
                else:
                    print(f"[DRY RUN] Email to {email}: {message}")

    print("Attendance check complete.")

if __name__ == "__main__":
    run_attendance_check()

