#need to provide comments for lines of code

############################################################################
#unzipping the .qza file
import zipfile

qzapath = 'asm-asv-table.qza'

with zipfile.ZipFile(qzapath, 'r') as z:
    #loops through file
    for fileinfo in z.namelist():
        print(fileinfo)

    z.extractall('qzaextract')


############################################################################
#convert .biom file to .csv
from biom import load_table

table = load_table("data_feature-table.biom")
df = table.to_dataframe(dense=True)

#converts file to a csv table
df.to_csv("exported_biom_data.csv")
print(df.shape)


############################################################################
#rearranging the feature_counts table to be more managable
import csv

with open("exported_biom_data.csv", newline="") as f_in, \
     open("feature_counts.csv", "w", newline="") as f_out:
    
    reader = csv.reader(f_in)
    writer = csv.writer(f_out)

    #column names
    writer.writerow(["sample_id", "feature_id", "count"])

    #read the first row, which contains the feature ID and sample IDs
    header = next(reader)
    #store all sample IDs, excluding the first column containing the feature ID
    sample_ids = header[1:]
    
    for row in reader:
        #read the feature ID from the first column
        feature_id = row[0]
        #pair each sample ID with its corresponding count value
        for sample_id, raw_value in zip(sample_ids, row[1:]):
            count = int(float(raw_value))
            #write only counts that are greater than zero
            if count != 0:
                writer.writerow([sample_id, feature_id, count])


############################################################################
#splitting the taxon column in the taxonomy.tsv file
import pandas as pd

input_file = "asm_asv_taxonomy.tsv"

output_file = "taxonomy_split.tsv"

taxonomy = pd.read_csv(input_file, sep="\t")

rank_prefixes = {"Domain":"d", "Phylum":"p", "Class":"c", "Order":"o", "Family":"f", "Genus":"g", "Species":"s"}

#extract each taxonomic rank into a new column
for column_name, prefix in rank_prefixes.items():
    #pattern for finding taxonomic ranks
    pattern = rf"(?:^|;){prefix}__([^;]*)"
    taxonomy[column_name] = taxonomy["Taxon"].str.extract(pattern, expand=False)

for column_name in rank_prefixes:
    #remove spaces and fill empty values
    taxonomy[column_name] = (taxonomy[column_name].str.strip().replace("", "NA").fillna("NA"))

taxonomy.to_csv(output_file, sep="\t", index=False)

#print rows and columns
print(f"{taxonomy.shape[0]} rows x {taxonomy.shape[1]} columns")
