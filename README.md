Mini Helpdesk / Ticketing API

Build a small JSON-only Rails API for a helpdesk/ticketing system where users can create support tickets, assign them, and discuss them via comments.

Focus on:

Rails conventions (models, associations, validations)

Enums & callbacks

Simple querying/filtering

A background job

A bit of testing

1. Models

Implement the following models and associations.

User

Fields:

email (string, required, unique)

name (string, required)

Associations:

has_many :reported_tickets, class_name: "Ticket", foreign_key: :reporter_id

has_many :assigned_tickets, class_name: "Ticket", foreign_key: :assignee_id, optional

Ticket

Fields:

title (string, required)

description (text, required)

status (string or integer-backed enum, required)

Allowed values: open, in_progress, resolved, closed

priority (string or integer-backed enum, required)

Allowed values: low, medium, high

reporter_id (User, required)

assignee_id (User, optional)

closed_at (datetime, optional)

Associations:

belongs_to :reporter, class_name: "User"

belongs_to :assignee, class_name: "User", optional: true

has_many :comments, dependent: :destroy

Business rules:

New tickets default to:

status = "open"

priority = "medium" if not given

closed_at:

Set automatically when status changes to closed

Cleared (set to nil) if the status changes from closed back to something else

Status transitions:

Allowed transitions:

open → in_progress, resolved, closed

in_progress → resolved, closed

resolved → closed, in_progress

closed → in_progress, resolved

If a status change is not allowed, add an error and prevent saving.

Comment

Fields:

body (text, required)

ticket_id (required)

user_id (required)

Associations:

belongs_to :ticket

belongs_to :user

2. API Endpoints (JSON)

All responses should be JSON. No views/templates needed.

You can assume a simple mocked authentication like:

def current_user
  User.first
end


(or similar) to focus on business logic.

Tickets
POST /tickets

Create a ticket.

Body example:

{
  "ticket": {
    "title": "Login is broken",
    "description": "I can't log in with my email.",
    "priority": "high",
    "assignee_id": 2
  }
}


Rules:

reporter should be the current_user.

Return the created ticket as JSON or validation errors.

GET /tickets

List tickets with optional filters via query params:

status (e.g. ?status=open)

assignee_id (e.g. ?assignee_id=2)

priority (e.g. ?priority=high)

Return a JSON array of tickets (basic fields + maybe reporter/assignee emails).

GET /tickets/:id

Return ticket details including:

Ticket fields

Reporter (id + email)

Assignee (if any)

Array of comments:

Each comment with: id, body, author (id + email), created_at

PATCH /tickets/:id

Update only:

status

priority

assignee_id

Validation:

Enforce allowed status transitions.

If invalid, respond with errors.

Comments
POST /tickets/:ticket_id/comments

Create a new comment on a ticket.

Body example:

{
  "comment": {
    "body": "We are looking into this."
  }
}


Rules:

user should be current_user.

Return the created comment or validation errors.

3. Background Job

When a ticket is resolved (status changes to resolved):

Enqueue a background job using ActiveJob.

The job should “notify” the reporter that the ticket is resolved.

Implementation can be simple:

For example, log a message like:
"Notify #{ticket.reporter.email}: Ticket ##{ticket.id} has been resolved."

You can use the default :async adapter; no need for a full Sidekiq setup unless you want to.

Trigger this from the Ticket model (or a service) when the status changes to resolved.

4. Validation & Scopes / Querying

Add some basic scopes to Ticket:

.by_status(status)

.by_priority(priority)

.by_assignee(user_id)

Use these scopes in the GET /tickets index endpoint for filtering.

Model validations to add:

Ticket:

title, description, status, priority, reporter presence

Comment:

body, ticket, user presence

User:

email presence + uniqueness

name presence

And of course, the custom validation for allowed status transitions.

5. Tests (RSpec preferred)

Write tests for at least:

Ticket model

Validations:

Requires title, description, reporter, etc.

Status transitions:

Valid transitions succeed.

Invalid transitions add errors & do not save.

closed_at behavior:

Set when status becomes closed

Cleared when status moves away from closed

Tickets controller

POST /tickets

Creates a ticket with the current user as reporter

Returns JSON + success status

Returns errors on invalid input

GET /tickets

Returns a list

Applies filters (e.g. by status or assignee_id)

PATCH /tickets/:id

Updates status when allowed

Returns errors for invalid transitions

(You don’t need full coverage, but hit the core logic.)

6. Bonus Ideas (Optional, if there’s time)

Totally optional polish:

Add pagination to GET /tickets (e.g. using page & per_page params).

Add a search param to filter tickets by title substring.

Return a simple error format like:

{
  "errors": {
    "status": ["transition not allowed from open to closed"]
  }
}


Extract status transition logic into a small PORO/service if you want to show off design.