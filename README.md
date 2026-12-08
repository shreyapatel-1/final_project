# Investigating the effectiveness of bioremediators on pesticide remediation using SQL database analysis  
Hannia Flores-Martinez, Shreya Patel, Jeremy Welton  
California State University, Monterey Bay  
BIO 380: Practical Computing in Science  
Professor Rahil Ryder  
December 8, 2026  

### Background
Bioremediation is the process that uses living organisms and biological processes to reduce environmental contaminants. Microorganisms such as bacteria and fungi can help break down certain pollutants but further action is needed to fully remove them. Because pesticides are typically used in soil and water, pollution-removal methods (helps deal with pesticides outbreaks/dangers). Microorganisms such as fungi and bacteria can aid in the breakdown of harmful pesticides—they produce an enzyme that carries out reactions such as oxidation and reduction that change the chemical structure of these harmful substances (Chia et al., 2024).  

### Research Question and Project Objectives
The main research objective is how an SQL database can be used to organize and analyze microbial and chemical data to investigate the effectiveness of bioremediators on pesticide remediation. The experimentation is done by creating a bioreactor system that would store the pesticide-eating bacteria and remove pesticide residues from farm wastewater before being released into the ecosystem once more (cited from the ARI_IPM_Project 2023 v2 grant proposal).  

### Methodology
The database along with its tables were initially created in python with the analysis conducted in VS Code under the SQLite extension. The database was created using the module ‘sqlite3’ and to also create and modify the tables within the database. The data tables were analyzed using the open-source library called ‘pandas’.  
SQL queries were then used to analyze the difference in pesticide concentration before and after treatment. This was done through joining the ‘chemicals’ and ‘pestsamples’ tables to analyze if pesticide remediation was effective in reducing the concentration of pesticides. To quickly analyze the concentrations for specific pesticides, the average concentration under each treatment was taken.  

### Results
There were 802 samples, 24598 taxonomic records, and 29067 microbial feature count records. We found 15 Chemical sample records from the Physis Chemical Results that contained measurements for the three groups of pesticides. Each sample tested 19 different pesticides between 2 bioreactors and measured both before and after Spike treatment. The pesticide groups were Neonictoids (Imidacloprid Thiamethoxam d3-Clothiandin Dinotefuran Imidacloprid), Organophosphates (Malathion Bolstar Diazinon Bifenthrin Cyfluthrin), and Pyrethrins (Cyhalothrin Cypermethrin d5-Bifenthrin d5-Fenvalerate Danitol Esfenvalerate). Each Pesticide was identified by its group and sorted into the Pesticides table.  
The query we performed selected the average percentage of each pesticide group in each sample, and compared Pre and Post treatment means. This was done by selecting avg(%) in the chemicals table, joining it to the pestsamples table on pestsample.sample_id=chemicals.sample_id doing a subquery where Treatment = Pre or Treatment = Post.  

## Conclusion
This project focused on developing a SQL database to organize chemical data collected from bioremediation. By combining information from multiple files into structured tables, we were able to create an organized database that allowed other researchers to access and view the information. Access to specific records allows researchers to make direct comparisons between different pesticide groups both before and after spike treatment.  
