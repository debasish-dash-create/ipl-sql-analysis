import sqlite3
import csv

# Connect to your existing db
conn = sqlite3.connect('ipl.db')
cursor = conn.cursor()

def import_csv(file_path, table_name):
    with open(file_path, 'r', encoding='utf-8') as f:
        reader = csv.reader(f)
        header = next(reader) # Get column names from first row
            
        # Create table dynamically based on CSV headers
        columns = ", ".join([f'"{col}" TEXT' for col in header])
        cursor.execute(f'DROP TABLE IF EXISTS {table_name}')
        cursor.execute(f'CREATE TABLE {table_name} ({columns})')
            
        # Insert data
        placeholders = ", ".join(['?' for _ in header])
        query = f'INSERT INTO {table_name} VALUES ({placeholders})'
        cursor.executemany(query, reader)
        print(f"Imported {table_name} successfully.")

# Run for both files
import_csv('data/matches.csv', 'matches')
import_csv('data/deliveries.csv', 'deliveries')

conn.commit()
conn.close()