CREATE TABLE roles (id smallint PRIMARY KEY, name text UNIQUE NOT NULL);
INSERT INTO roles VALUES (1,'STUDENT'),(2,'ORGANIZER'),(3,'ADMIN');
CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), role_id smallint NOT NULL REFERENCES roles,
  full_name text NOT NULL, email text NOT NULL, phone text, student_id text UNIQUE,
  organization text, password_hash text NOT NULL, is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now());
CREATE UNIQUE INDEX users_email_key ON users (lower(email));
CREATE TABLE event_categories (id serial PRIMARY KEY, name text UNIQUE NOT NULL);
CREATE TABLE events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organizer_id uuid NOT NULL REFERENCES users,
  category_id int NOT NULL REFERENCES event_categories, title text NOT NULL,
  description text NOT NULL, image_url text, venue text NOT NULL,
  starts_at timestamptz NOT NULL, ends_at timestamptz NOT NULL,
  registration_deadline timestamptz NOT NULL, capacity int NOT NULL CHECK (capacity > 0),
  status text NOT NULL DEFAULT 'DRAFT' CHECK (status IN
    ('DRAFT','PENDING_APPROVAL','PUBLISHED','REJECTED','CANCELLED','COMPLETED')),
  created_at timestamptz NOT NULL DEFAULT now(),
  CHECK (ends_at > starts_at), CHECK (registration_deadline <= starts_at));
CREATE INDEX events_discovery ON events (status, starts_at);
CREATE TABLE ticket_types (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), event_id uuid NOT NULL REFERENCES events,
  name text NOT NULL, price numeric(10,2) NOT NULL CHECK (price >= 0),
  capacity int NOT NULL CHECK (capacity > 0), UNIQUE (event_id, name), UNIQUE (id, event_id));
CREATE TABLE registrations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), user_id uuid NOT NULL REFERENCES users,
  event_id uuid NOT NULL REFERENCES events, created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, event_id));
CREATE TABLE tickets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), registration_id uuid NOT NULL REFERENCES registrations,
  ticket_type_id uuid NOT NULL REFERENCES ticket_types, token text UNIQUE NOT NULL,
  status text NOT NULL DEFAULT 'ACTIVE' CHECK (status IN
    ('ACTIVE','USED','CANCELLED','EXPIRED','REFUNDED')),
  created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), registration_id uuid NOT NULL REFERENCES registrations,
  amount numeric(10,2) NOT NULL CHECK (amount >= 0), provider text NOT NULL DEFAULT 'MOCK',
  status text NOT NULL CHECK (status IN ('PENDING','SUCCESS','FAILED','CANCELLED')),
  created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE check_ins (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(), ticket_id uuid UNIQUE NOT NULL REFERENCES tickets,
  checked_in_by uuid NOT NULL REFERENCES users, checked_in_at timestamptz NOT NULL DEFAULT now());
