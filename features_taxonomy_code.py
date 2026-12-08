#adding features, feature_counts, and taxonomy tables to database
import pandas as pd
import sqlite3

counts = pd.read_csv("feature_counts.csv")
taxonomy = pd.read_csv("taxonomy_split.tsv", sep="\t")

#removes duplicate feature_id values
features = counts[["feature_id"]].drop_duplicates()

conn = sqlite3.connect("bioremediation.db")

conn.execute("PRAGMA foreign_keys = ON")

#creates Features table with unique feature_ids
conn.execute("""
CREATE TABLE Features (
    feature_id TEXT PRIMARY KEY
)
""")

#creates taxonomy table with primary and foreign keys (references features table)
conn.execute("""
CREATE TABLE Taxonomy (
    feature_id TEXT PRIMARY KEY,
    Taxon TEXT,
    Confidence REAL,
    domain TEXT,
    phylum TEXT,
    class_name TEXT,
    order_name TEXT,
    family TEXT,
    genus TEXT,
    species TEXT,
    FOREIGN KEY (feature_id) REFERENCES Features(feature_id)
)
""")

#creates feature_counts table with foreign key (references features table)
conn.execute("""
CREATE TABLE Feature_Counts (
    feature_id TEXT NOT NULL,
    sample_id TEXT NOT NULL,
    count INTEGER NOT NULL,
    PRIMARY KEY (feature_id, sample_id),
    FOREIGN KEY (feature_id) REFERENCES Features(feature_id)
)
""")

#saves all tables
features.to_sql("Features", conn, if_exists="append", index=False)
taxonomy = taxonomy[taxonomy["feature_id"].isin(features["feature_id"])]
taxonomy.to_sql("Taxonomy", conn, if_exists="append", index=False)
counts.to_sql("Feature_Counts", conn, if_exists="append", index=False)

conn.commit()
conn.close()
