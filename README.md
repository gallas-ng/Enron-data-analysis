### Project Overview

This project explores the Enron email dataset as a communication network within a large corporation during a critical historical period (1999–2002). Using statistical analysis, network exploration, temporal dynamics, and text mining, the project aims to understand patterns of email activity, organizational roles, and message content. An interactive Shiny application complements the analysis to allow dynamic exploration of the data.

Data Description

The project uses a pre-processed dataset provided in Enron.Rdata, which contains four relational tables:

 - employeelist: Employee identifiers, names, job status, and up to four associated email addresses.

 - message: Metadata for all emails (sender, date, subject).

 - recipientinfo: Recipient information for each message (TO, CC, BCC).

 - referenceinfo: Additional message references.

Only communications within the 1999–2002 period are considered, corresponding to the most active and historically significant phase of Enron.


enron_analysis.Rmd: R Markdown file containing all analyses, code, and interpretations.

enron_analysis.html: Compiled HTML version of the R Markdown file.

app.R: Shiny application for interactive data exploration.

Enron.Rdata: Pre-processed Enron dataset.

### Main Analyses

The project includes:

 - Identification of the most active senders and recipients.

 - Analysis of communication patterns by employee status.

 - Temporal dynamics of email activity, with reference to key public events.

 - Construction of sender–recipient communication networks.

 - Basic text analysis of email subjects.

 - Interactive exploration through a Shiny dashboard.
