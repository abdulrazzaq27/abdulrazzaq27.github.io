---
title: "Building Retry-Safe Receipt Ingestion with SHA-256 and PostgreSQL"
description: "How SPARK combines SHA-256 content hashing, PostgreSQL uniqueness constraints, durable background jobs and transactional checkpoints to prevent duplicate financial records."
tags:
  - Node.js
  - PostgreSQL
  - Backend Engineering
  - System Design
related_projects:
  - spark
---

When building SPARK, a financial automation platform for startups, we encountered an important backend engineering problem: how do you prevent the same receipt from creating multiple financial records?

Receipts can arrive through Telegram, WhatsApp or a REST API. Users can resend attachments, webhook providers can retry events, and background workers can restart unexpectedly.

In a financial application, those scenarios can lead to incorrect expense totals unless the ingestion pipeline is designed to handle repeated submissions safely.

Here is how we approached this problem in SPARK.

<figure>
  <img src="{{ '/assets/retry-safe-receipt-ingestion.svg' | relative_url }}" width="420" height="866" alt="SPARK receipt ingestion flow. An organization-scoped SHA-256 lookup can reuse existing IDs. New receipts are archived in Drive and written to PostgreSQL under a uniqueness constraint. A losing insert rolls back and triggers a cleanup attempt. A separate heuristic flags possible duplicates for review." />
  <figcaption>PostgreSQL enforces uniqueness for exact-file matches. Potential matches based on transaction details go to human review.</figcaption>
</figure>

## 1. Identifying receipts by their content

A filename is not a reliable identifier. The same receipt can be uploaded as receipt.pdf, invoice.pdf or any other filename.

Instead, SPARK computes a SHA-256 digest of the received file bytes.

~~~ javascript
function hashBuffer(buffer) {
  return crypto
    .createHash('sha256')
    .update(buffer)
    .digest('hex');
}
~~~

The result is a 64-character hexadecimal digest.

Renaming a file does not change its digest when its contents remain identical. This allows the ingestion service to recognize repeated uploads independently of their filenames.

Deduplication is scoped to an organization. Identical bytes produce the same digest across organizations, but the lookup and uniqueness constraint use the organization ID together with the digest. Different organizations can legitimately upload the same document without interfering with one another.

## 2. Checking for existing documents

Before uploading a new receipt to Google Drive and inserting its financial record, the ingestion service checks whether its digest already exists within the workspace.

The lookup is conceptually straightforward:

~~~ sql
SELECT id, transaction_id
FROM documents
WHERE organization_id = $1
  AND content_hash = $2
LIMIT 1;
~~~

If a matching document exists, the service returns the original document and transaction identifiers.

The API responds successfully with a result indicating that the receipt is a duplicate rather than creating another ledger entry.

This makes ordinary repeated submissions safe.

However, a lookup alone is insufficient.

## 3. Handling concurrent submissions

Consider two requests arriving almost simultaneously with identical receipt contents.

Both requests calculate the same digest.

Both query PostgreSQL.

Both find that the document does not yet exist.

Without a database-level guarantee, both could create financial records.

SPARK addresses this using a composite uniqueness constraint:

~~~ sql
UNIQUE (organization_id, content_hash)
~~~

PostgreSQL becomes the final authority on whether a document can be inserted.

If two concurrent transactions attempt to persist the same receipt, only one can successfully commit the matching document. The other encounters PostgreSQL error 23505, and its database transaction rolls back.

The losing request cannot leave behind a duplicate ledger entry.

At the reviewed revision, the signed API returns HTTP 409 for this concurrency conflict. A later retry can discover the committed document and return the ordinary duplicate response.

The lesson is simple: application-level checks improve efficiency, but database constraints enforce correctness.

## 4. Extending deduplication across Telegram and WhatsApp

My contributions to SPARK included replacing the earlier n8n-based messaging automation with native Telegram and WhatsApp ingestion.

This introduced another reliability problem.

Webhook providers can deliver an event more than once. Workers can also fail or restart while processing a receipt.

We handle this at multiple levels:

- Provider event identifiers help suppress repeated webhook deliveries.
- Durable background jobs preserve ingestion work across worker interruptions.
- SHA-256 detects identical attachments submitted through separate events.
- Transactional ingestion checkpoints allow reclaimed jobs to reuse previously committed results.
- PostgreSQL advisory locks coordinate inbound processing across worker replicas.

The file digest and provider event identifiers solve different problems.

One identifies the content being processed. The other identifies a particular delivery event.

Combining these mechanisms provides stronger protection than relying on either mechanism independently.

## 5. Handling failures across PostgreSQL and Google Drive

Receipt files are archived in Google Drive, while financial records and document metadata are stored in PostgreSQL.

These are independent systems, so a PostgreSQL rollback cannot automatically undo a Google Drive upload.

For example, a file upload might succeed before a database insert encounters a uniqueness conflict.

SPARK attempts to delete the newly uploaded file when database persistence fails. If cleanup fails, the service attempts to register the file for background cleanup.

This is a form of compensating action.

It is not a fully atomic distributed transaction. A process interruption at the wrong moment can still leave an untracked Drive file.

Recognizing this limitation is important. Reliability comes from understanding failure boundaries, not merely wrapping database operations in transactions.

## 6. Exact duplicates versus possible duplicates

SHA-256 is effective for identifying identical file contents, but it cannot establish that two visually similar receipts represent the same purchase.

Cropping an image, recompressing it, changing PDF metadata or photographing the same receipt again can produce a different digest.

SPARK therefore also uses a separate transaction-matching heuristic.

It compares factors such as:

- Transaction amount.
- Transaction type.
- Vendor name.
- Transaction date proximity.

Potential matches are flagged for human review rather than automatically discarded.

This distinction matters because two legitimate purchases can have identical amounts and vendor names.

A system that aggressively deletes possible duplicates could introduce financial errors of its own.

## 7. What I would improve next

The current messaging pipeline can perform attachment downloads, OCR and AI extraction before checking the file digest.

Moving exact-file detection earlier, where practical, could avoid unnecessary extraction work for previously processed attachments.

Other potential improvements include:

- Periodic reconciliation of stored files against database records.
- More consistent responses for concurrent duplicate submissions.
- Stronger recovery coverage around external uploads and database commits.
- Automated concurrency tests covering repeated delivery and worker interruptions.

These are improvement opportunities, not features I am claiming have already been implemented.

## Key takeaways

Building reliable ingestion systems requires more than generating a hash.

The important engineering principles are:

- Scope content identity to the appropriate tenant.
- Use database constraints to enforce uniqueness.
- Design background jobs for retries and recovery.
- Distinguish event identity from content identity.
- Account for failures across independent storage systems.
- Keep uncertain duplicate matches separate from exact duplicates.

SPARK combines these principles to reduce duplicate financial records while supporting automated receipt ingestion across multiple channels.

## Project and attribution

SPARK is a collaborative project. The original SHA-256 deduplication mechanism and database uniqueness constraint were implemented by Osman Bin Nasir. My contributions include native messaging ingestion, durable automation jobs, transactional checkpoints, text-note deduplication improvements and related recovery mechanisms.

This article describes the implementation reviewed at repository revision 5295b94.

[SPARK source code](https://github.com/Osman-bin-nasir/SPARK)

[SPARK technical case study]({{ '/projects/spark/' | relative_url }})

[SPARK product website](https://www.sparkmetrics.online/)

---

Written by Abdul Razzaq — Full-Stack Software Engineer & Applied AI Developer, Hyderabad, India.

[Portfolio]({{ '/' | relative_url }})

[GitHub]({{ site.github_profile }})
