#!/bin/bash

DEV_DIR="/c/Users/gelsc/jupyter Repository/subscriber-pipeline-starter-kit/subscriber-pipeline-starter-kit/dev"
PROD_DIR="/c/Users/gelsc/jupyter Repository/subscriber-pipeline-starter-kit/subscriber-pipeline-starter-kit/prod"
notebook="$DEV_DIR/Data_Pipeline.ipynb"
output_nb="$PROD_DIR/update_pipeline_out.ipynb"
LOG_FILE="$DEV_DIR/newlogs.log"
ERROR_LOG="$DEV_DIR/change.log"

echo "========== Deployment Started: $(date) =========="

# 1. Run Jupyter Notebook via papermill
papermill "$notebook" "$output_nb"

# 2. Check for errors
if [ -s "$ERROR_LOG" ]; then
    echo "❌ Errors detected in $ERROR_LOG. Aborting deployment."
    exit 1
fi

# 3. Check newlogs for recent updates
LAST_LOG=$(tail -n 2 "$LOG_FILE")

if [[ "$LAST_LOG" == *"Data successfully written to a CSV_FILE"* ]]; then
    echo "✅ Update detected: $LAST_LOG"

    # 4. Move updated files from dev → prod
    mv "$DEV_DIR/Customer_data.csv" "$PROD_DIR/"
    mv "$DEV_DIR/cleanedData_.db" "$PROD_DIR/" 2>/dev/null

    echo "✅ Files moved to production."
else
    echo "ℹ️ No updates found. Nothing moved."
fi

echo "========== Deployment Finished: $(date) =========="
