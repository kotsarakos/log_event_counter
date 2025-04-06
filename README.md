
# Log Event Counter

This is a simple Bash script to analyze a log file and count the occurrences of events for each day.

## Usage

1. Save the script as `log_event_counter.sh`.
2. Make it executable by running:

   ```bash
   chmod +x log_event_counter.sh
   ```

3. Run the script with a log file as an argument:

   ```bash
   ./log_event_counter.sh <log_file>
   ```

   Replace `<log_file>` with the path to your log file.

## Example

If the log file contains:

```
2025-04-06 event1
2025-04-06 event2
2025-04-07 event3
2025-04-06 event4
```

The script will output:

```
3 2025-04-06
1 2025-04-07
```

This means there were 3 events on April 6th, 2025, and 1 event on April 7th, 2025.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
