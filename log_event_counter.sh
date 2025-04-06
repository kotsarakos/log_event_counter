#!/bin/bash
# Check if a log file argument is provided
if [ "$#" -eq 0 ]; then
echo "Usage: $0 <file>"
exit 1
fi
# Assign the value of the first command-line argument to the variable file
file="$1"
# Check if the log file exists
if [ ! -f "$file" ]; then
echo "The log file $file does not exist."
exit 1
fi
# Use awk to extract the month and day, and count the occurrences for each day
# awk '{print $1, $2}' "$file" extracts the first two columns from each line of the file
# We use "|" pipe in order to 'sort' the outut
# after we use again pipe for the sorted output this time in order to count the number of occurrences of
#each unique line
# finally we get the output via "|" pipe and we print the count and the first three columns.
events_per_day=$(awk '{print $1, $2}' "$file" | sort | uniq -c | awk '{print $1, $2,$3}')
# print the results
echo "$events_per_day"
