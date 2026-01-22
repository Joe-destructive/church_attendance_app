import csv
import calendar
from datetime import datetime, timedelta, date

# Function to check if a Coptic year is leap (for New Coptic Calendar)
def is_coptic_leap_year(ncc_year):
    """New Coptic Calendar: Leap if Gregorian year (ncc_year + 284) is leap"""
    return calendar.isleap(ncc_year + 284)

# Function to get next Coptic date
def next_coptic_date(current_year, current_month, current_day, is_new_calendar=True):
    """Calculate next day in Coptic calendar"""
    
    # Check if leap year
    if is_new_calendar:
        leap = is_coptic_leap_year(current_year)
    else:
        # Old Coptic Calendar: leap if year is divisible by 4
        leap = ((current_year + 285) % 4 == 0)
    
    # Handle end of month/year
    if current_month == 13:  # Pi Kogi Enavot (small month)
        if current_day == 6:
            return current_year + 1, 1, 1  # New year
        elif current_day == 5 and leap:
            return current_year, 13, 6  # Leap day
        elif current_day == 5 and not leap:
            return current_year + 1, 1, 1  # New year
        else:
            return current_year, 13, current_day + 1
    else:  # Normal month (30 days)
        if current_day == 30:
            return current_year, current_month + 1, 1
        else:
            return current_year, current_month, current_day + 1

# Main function to generate calendar
def generate_coptic_calendar(start_date, years=500):
    """Generate Coptic calendar for given number of years"""
    
    # Start date: August 29, 2019 = NCC Year 1736, Month 1, Day 1
    current_gregorian = start_date
    ncc_year, ncc_month, ncc_day = 1736, 1, 1
    occ_year, occ_month, occ_day = 1735, 12, 23
    
    calendar_data = []
    
    # Calculate number of days
    total_days = int(years * 365.25)
    
    print(f"Generating {total_days} days of calendar...")
    
    for day_num in range(total_days):
        # Get weekday
        weekday = current_gregorian.strftime("%A")
        
        # Check if 1 Tout (Coptic New Year)
        is_1_tout = (ncc_month == 1 and ncc_day == 1)
        
        # Add to calendar
        calendar_data.append({
            'gregorian_date': current_gregorian.strftime("%Y-%m-%d"),
            'gregorian_year': current_gregorian.year,
            'gregorian_month': current_gregorian.month,
            'gregorian_day': current_gregorian.day,
            'weekday': weekday,
            'ncc_year': ncc_year,
            'ncc_month': ncc_month,
            'ncc_day': ncc_day,
            'occ_year': occ_year,
            'occ_month': occ_month,
            'occ_day': occ_day,
            'is_1_tout': is_1_tout
        })
        
        # Get next dates
        current_gregorian += timedelta(days=1)
        ncc_year, ncc_month, ncc_day = next_coptic_date(ncc_year, ncc_month, ncc_day, True)
        occ_year, occ_month, occ_day = next_coptic_date(occ_year, occ_month, occ_day, False)
        
        # Progress indicator
        if day_num % 10000 == 0:
            print(f"Processed {day_num}/{total_days} days...")
    
    print(f"Generated {len(calendar_data)} calendar entries")
    return calendar_data

# Function to save to CSV
def save_to_csv(calendar_data, filename="coptic_calendar_simple.csv"):
    """Save calendar data to CSV file"""
    
    print(f"Saving to {filename}...")
    
    with open(filename, 'w', newline='', encoding='utf-8') as csvfile:
        fieldnames = [
            'gregorian_date',
            'gregorian_year',
            'gregorian_month', 
            'gregorian_day',
            'weekday',
            'ncc_year',
            'ncc_month',
            'ncc_day',
            'occ_year',
            'occ_month',
            'occ_day',
            'is_1_tout'
        ]
        
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
        writer.writeheader()
        
        for entry in calendar_data:
            writer.writerow(entry)
    
    print(f"✅ CSV saved: {filename}")
    print(f"✅ Total entries: {len(calendar_data)}")

# Function to generate Easter/Pascha dates (simplified version)
def calculate_easter_dates(start_year, end_year):
    """Calculate Orthodox Easter dates using Gauss's algorithm"""
    
    print("Calculating Easter dates...")
    
    easter_dates = {}
    
    for year in range(start_year, end_year + 1):
        # Gauss's algorithm for Orthodox Easter
        a = year % 19
        b = year % 4
        c = year % 7
        
        # For years 1900-2099
        d = (19 * a + 16) % 30
        e = (2 * b + 4 * c + 6 * d) % 7
        
        # Easter is March (22 + d + e) or April (d + e - 9)
        day = 22 + d + e
        
        if day <= 31:
            month = 3  # March
        else:
            month = 4  # April
            day = d + e - 9
        
        # Convert to Gregorian (add 13 days for 20th-21st century)
        easter_date = date(year, month, day) + timedelta(days=13)
        
        easter_dates[year] = easter_date
        
        # Progress indicator
        if year % 50 == 0:
            print(f"  Calculated Easter for {year-start_year}/{end_year-start_year} years...")
    
    print(f"✅ Calculated Easter for {len(easter_dates)} years")
    return easter_dates

# Main execution
if __name__ == "__main__":
    # Start date: August 29, 2019
    start_date = date(2019, 8, 29)
    
    # Generate calendar for 500 years
    print("=" * 50)
    print("Generating New Coptic Calendar")
    print("=" * 50)
    
    # Generate the calendar
    calendar_data = generate_coptic_calendar(start_date, years=500)
    
    # Save to CSV
    save_to_csv(calendar_data)
    
    # Also generate a simpler CSV with just key information
    simple_filename = "coptic_calendar_basic.csv"
    print(f"\nCreating basic version: {simple_filename}")
    
    with open(simple_filename, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['gregorian_date', 'ncc_year', 'ncc_month', 'ncc_day', 'is_1_tout'])
        
        for entry in calendar_data:
            writer.writerow([
                entry['gregorian_date'],
                entry['ncc_year'],
                entry['ncc_month'],
                entry['ncc_day'],
                entry['is_1_tout']
            ])
    
    print(f"✅ Basic CSV saved: {simple_filename}")
    
    # Calculate Easter dates for 500 years
    print("\n" + "=" * 50)
    print("Calculating Easter Dates")
    print("=" * 50)
    
    easter_dates = calculate_easter_dates(2020, 2519)
    
    # Save Easter dates to CSV
    easter_filename = "easter_dates.csv"
    with open(easter_filename, 'w', newline='', encoding='utf-8') as csvfile:
        writer = csv.writer(csvfile)
        writer.writerow(['year', 'easter_date'])
        
        for year, easter_date in sorted(easter_dates.items()):
            writer.writerow([year, easter_date.strftime("%Y-%m-%d")])
    
    print(f"✅ Easter dates saved: {easter_filename}")
    
    print("\n" + "=" * 50)
    print("COMPLETED SUCCESSFULLY!")
    print("=" * 50)
    print(f"Files created:")
    print(f"1. coptic_calendar_simple.csv - Full calendar data")
    print(f"2. coptic_calendar_basic.csv - Basic calendar (Gregorian ↔ Coptic)")
    print(f"3. easter_dates.csv - Easter dates for 500 years")
    print("\nAll files are in the same directory as this script.")