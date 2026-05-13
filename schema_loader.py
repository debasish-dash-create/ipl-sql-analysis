import sqlite3

conn = sqlite3.connect('ipl.db')
cursor = conn.cursor()

cursor.execute("SELECT sql FROM sqlite_master WHERE type='table';")
schemas = cursor.fetchall()

with open('schema.sql', 'w') as f:
    for s in schemas:
        f.write(s[0] + ';\n\n')

print("schema.sql created.")
conn.close()