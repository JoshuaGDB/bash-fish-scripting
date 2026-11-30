bash-fish-scripting

Bash scripts for training and automation.

Scripts
#	File	What it does	Input	Example output
1	1_get_name.sh	Asks for a name and greets the user, then asks for a city and country (10-second timeout).	Name; city and country	Привет, Ann! / Вы из Belgrade, Serbia
2	2_server_date.sh	Attempts to print the date in a custom format, then prints the default date.	None	See Known issues
3	3_get_three_numbers.sh	Reads three numbers and prints their sum.	1 2 3	Сумма: 6
4	4_get_median_number.sh	Reads three numbers and prints their integer average.	1 2 4	Среднее число: 2
5	5_output_three_parameters.sh	Reads up to three values and prints them with the count of non-empty values.	1 2	Количество чисел: 2
6	6_print_numbers.sh	Prints the numbers 1 to 10, one per line.	None	1 … 10
7	7_nums_sum.sh	Prints the sum of the numbers 1 to 10.	None	55
8	8_max3.sh	Returns the largest of three numbers, for three example sets.	None (examples are in the script)	9, 677, 592592495293992395
9	9_find_directory.sh	Counts *.sh files in a directory. Prints an error if the path is not a directory.	None (paths are in the script)	Count per directory
10	10_find_directory_and_count_all_files.sh	Counts all regular files in a directory, including subdirectories.	None (paths are in the script)	Count per directory
11	11_odd_nums_sum.sh	Prints the sum of odd numbers from 1 to 10.	None	25
12	12_count_sum_start_and_finish.sh	Prints the sum of all integers from start to finish.	None (values are in the script)	18270 for 54 to 198
Usage examples
bash
bash 3_get_three_numbers.sh
# Введите 3 числа через пробел: 1 2 3
# Сумма: 6

bash 10_find_directory_and_count_all_files.sh
# Prints the number of files in /usr/local/bin, $HOME, and /log/bin (error if missing)

To run a script with fixed input without typing it:

bash
printf "1 2 3\n" | bash 3_get_three_numbers.sh
Known issues
2_server_date.sh: the line date %H %M %S is not a valid date format. It prints date: extra operand '%M'. The format should be date "+%H %M %S".
4_get_median_number.sh: the script computes the integer average, not the median. The file name and the function name (get_avg_number) do not match the median. Rename the file, or compute the median by sorting the three numbers and taking the middle one.
9_find_directory.sh: /log/bin is a sample path that usually does not exist, so the script prints an error for it. Replace it with a real path before running.
