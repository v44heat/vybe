# API
Responses: `{success, data}` or `{success:false, message}`.

`GET /api/health`: 200 when the database is reachable, 503 otherwise.

## Authentication (`/api/auth`)
- `POST /register/student`: fullName, studentId, email, phone, password
- `POST /register/organizer`: fullName, email, phone, organization, password
- `POST /login`: email, password
- `GET /me`, `POST /logout`: need `Authorization: Bearer <token>`. Logout ends all of the account's sessions.

Register and login return `{token, user}`; tokens last 8 hours.
