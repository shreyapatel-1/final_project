import pandas as pd
import sqlite3 
import sys

if(len(sys.argv)<2):
    print('Command line formatting: python ThisScriptName -db <path to input database> -i <path to metadata tsv>')
    sys.exit()

for x in range(len(sys.argv)):    
    if(sys.argv[x] == '-db'):
        db = sys.argv[x+1]
    if(sys.argv[x]=='-i'):
        data = sys.argv[x+1]

TableName = input('Table Name: ')

conn = sqlite3.connect(db)

metadata = pd.read_csv(data,sep='\t')

metadata.to_sql(TableName,conn,if_exists='append',index=False)

conn.close()