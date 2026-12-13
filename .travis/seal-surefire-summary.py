"""Print a surefire summary (skipped tests with reasons, then totals) as the
last output of the Travis test run. Exits non-zero on failures/errors."""
import glob
import os
import sys
import xml.etree.ElementTree as ET

report_dir = sys.argv[1] if len(sys.argv) > 1 else "target/surefire-reports"
files = sorted(glob.glob(os.path.join(report_dir, "TEST-*.xml")))
total = failures = errors = skipped = 0
skipped_lines = []
failed_lines = []
for path in files:
    root = ET.parse(path).getroot()
    for case in root.iter("testcase"):
        total += 1
        name = "%s.%s" % (case.get("classname"), case.get("name"))
        sk = case.find("skipped")
        if sk is not None:
            skipped += 1
            reason = sk.get("message") or (sk.text or "").strip() or "@Ignore / assumption (no message)"
            skipped_lines.append("SKIPPED: %s -- %s" % (name, reason))
        elif case.find("failure") is not None:
            failures += 1
            failed_lines.append("FAILED: %s" % name)
        elif case.find("error") is not None:
            errors += 1
            failed_lines.append("ERROR: %s" % name)

print("Surefire report files: %d" % len(files))
for line in failed_lines:
    print(line)
for line in skipped_lines:
    print(line)
passed = total - failures - errors - skipped
print("TOTAL: Tests run: %d, Passed: %d, Failures: %d, Errors: %d, Skipped: %d"
      % (total, passed, failures, errors, skipped))
sys.exit(1 if (failures or errors or not files) else 0)
