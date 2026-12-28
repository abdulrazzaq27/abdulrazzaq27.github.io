---
title: SPARK
seo_title: SPARK – AI Receipt Processing for Startup Finance
seo_description: Abdul Razzaq contributed receipt extraction, duplicate detection and PostgreSQL retrieval to SPARK, a live finance platform for startup teams.
order: 2
category: Financial operations
status: Live
description: I contributed receipt processing and dashboards to SPARK so startup teams can track spending and cash runway without retyping receipts.
intro: SPARK helps startup teams turn receipts from Telegram and WhatsApp into a ledger they can review. As a full-stack contributor, I worked on receipt extraction and deduplication, built React dashboards, and used PostgreSQL and pgvector for transaction retrieval.
stack: React · Node.js · PostgreSQL · pgvector · Docker · AWS
software_type: WebApplication
software_credit: contributor
repo_url: https://github.com/Osman-bin-nasir/SPARK
repo_label: Team source
demo: https://www.sparkmetrics.online/
demo_label: Product site
image: spark.webp
width: 1360
height: 850
alt: SPARK’s landing page showing a sample cash balance, monthly spending and recent receipts
---
## From chat to a ledger

Receipts arrive in team chats, often as photos or forwarded files. Asking every employee to maintain a shared spreadsheet creates a second job, and two people forwarding the same receipt can inflate the total.

I integrated Telegram and WhatsApp webhooks with an extraction pipeline. It reads the vendor, amount and category from a receipt. Low-confidence records can go to a person for review.

## Catching duplicates

I used a SHA-256 digest to identify an identical attachment within an organisation. A new photo of the same receipt has different bytes, so a second check looks for similar transactions around the same date and amount. A possible match needs review because two purchases can legitimately cost the same amount.

## Making totals useful

I built React dashboards for monthly burn, runway and budget alerts. The Express API reads from PostgreSQL, and pgvector supports finding related records when a founder asks a question in plain language. The matching transactions give them a way to check the answer.

I packaged the services with Docker and set up deployment to AWS Elastic Beanstalk through GitHub Actions.
