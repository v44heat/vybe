# VYBE
Your campus. Your events. Your moment. Android app (Flutter), Express API, PostgreSQL.

## Requirements
Flutter (stable) with Android Studio, Node.js 20+, PostgreSQL 14+, Git. Check with `flutter doctor`, `node -v`, `psql --version`.

## Database (in psql as the postgres superuser)
    CREATE USER vybe WITH PASSWORD 'choose-a-password';
    CREATE DATABASE vybe OWNER vybe;

## Backend
    cd backend
    cp .env.example .env    # then set your password
    npm install
    npm run migrate
    npm test
    npm start

## Mobile (use Git Bash on Windows)
    cd mobile
    bash setup.sh           # first time only
    flutter analyze && flutter test
    flutter run             # emulator

Physical phone on the same Wi-Fi (allow port 5000 through the computer's firewall):

    flutter run --dart-define=API_BASE_URL=http://YOUR_LAN_IP:5000/api

## Authentication setup
In `backend/.env` set `JWT_SECRET` (and `ADMIN_EMAIL`, `ADMIN_PASSWORD` for the admin), then run `npm install`, `npm run migrate` and `npm run create-admin`.
