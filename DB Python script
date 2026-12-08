#Code used to make db using python script
import pandas as pd
import sqlite3

conn = sqlite3.connect("bioremediation.db")

metadata = pd.read_csv("../asm_metadata.v3.txt", sep="\t")

metadata = metadata.rename(columns={"#SampleID": "sample_id"})

metadata.to_sql("Samples", conn, if_exists="append", index=False)

conn.close()
