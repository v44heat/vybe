# Database schema
Source of truth: `backend/database/migrations/`. Tables: roles, users, event_categories, events, ticket_types, registrations, tickets, payments, check_ins.
Notifications, reports and activity_logs arrive with the phases that use them. Capacity and ticket-type/event matching are enforced in Phase 5 transactions.
