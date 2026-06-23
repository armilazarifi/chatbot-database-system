# Schema Notes

This document explains a few design decisions in `chatbot_system` that aren't
self-evident from the table definitions alone.

## Core domain vs. audit tables

The schema has two categories of tables:

**Core domain tables** (`sql/01_schema/02_create_tables.sql`): `users`,
`plans`, `payments`, `subscriptions`, `chats`, `messages`, `faqs`, `feedback`.
These model the actual chatbot product — accounts, billing, conversations,
and the feedback loop.

**Audit/log tables** (`sql/01_schema/03_create_log_tables.sql`):
`payment_logs` and `plan_change_logs`. These are not part of the product
domain. They exist purely so the triggers in `sql/05_triggers/` have
somewhere to write history. They are deliberately created in a separate
schema file and kept dashed-border in the ERD to make that distinction
visible at a glance.

- `payment_logs` records every `INSERT`, `UPDATE`, and `DELETE` performed on
  `payments` after the payment triggers are installed, along with the old and
  new amount and a timestamp. It is populated entirely by the trigger set in
  `payment_validation_and_logging.sql`.
- `plan_change_logs` records a snapshot whenever a user's subscription moves
  to a different plan than their previous one — old plan, new plan, whether
  the change was an upgrade or downgrade, lifetime payment total, and a
  breakdown of how many of the user's feedback ratings were low ( < 3 ) vs.
  high ( ≥ 3 ). It is populated by `trg_subscriptions_after_insert` in
  `plan_change_logging.sql`.

Neither log table has a foreign key back to the domain tables. This is
intentional for an audit trail: log rows should remain readable even if the
original payment or subscription row is later deleted, and the trigger
already captures the relevant identifying fields (user, payment id, plan
names) directly into the log row.

## Custom error code 2234

The payment triggers enforce that any inserted or updated `amount` must be
strictly greater than 0 and strictly less than 100,000,000 (100 million
Toman). If a statement violates this, the trigger raises a custom condition
with `SIGNAL SQLSTATE '45000'` and `MYSQL_ERRNO = 2234`, with a descriptive
message text. `45000` is the generic "unhandled user-defined exception"
SQLSTATE in MySQL; `2234` is an arbitrary project-specific error number
used here purely to make this particular validation failure distinguishable
from other errors when scripting around the database (e.g. in application
code that checks `err.errno === 2234`).

This means invalid inserts/updates are rejected at the database layer
before any row is written or logged.

## Iranian mobile number pattern

The query in `non_phone_pattern_messages.sql` looks for message text containing
a long run of digits (10 or more) that is *not* a valid Iranian mobile
number. Iranian mobile numbers follow the pattern `09XXXXXXXXX` (11 digits
starting with `09`). The regular expression supports both Latin digits
(`0-9`) and Persian/Eastern Arabic digits (`۰-۹`), so a phone number typed
fully in either script is recognized as valid and excluded from the result.

## Why `potential_customers` is a real table, not a view

The requirement asks for the result to be stored in a table named
`potential_customers`, not just queried. The query file therefore contains
a `CREATE TABLE IF NOT EXISTS` followed by an `INSERT ... SELECT`, exactly
as specified, rather than a `CREATE VIEW`. This is a point-in-time snapshot:
re-running the script will not refresh existing rows, which matches the
requirement's wording of "save into a table."
