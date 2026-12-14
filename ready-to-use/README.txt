CityBus Go - working apps
=========================

1. WEB APP (phones and computers, no install needed)
   https://polite-belekoy-89d04c.netlify.app
   iPhone: open in Safari > Share > Add to Home Screen
   Android: open in Chrome > menu > Install app

2. ANDROID APP
   CityBus_Go.apk - copy to the phone and open it.
   Allow "Install unknown apps" when asked. Works offline with sample data.

3. BACKEND + ADMIN DASHBOARD (Windows PC)
   Needs: Go 1.22+ and MySQL 8 installed.
   a) Open the backend folder, copy .env.example to .env, and set MYSQL_DSN and JWT_SECRET.
   b) In the backend folder, run:  go run ./cmd/server
      (it creates the database and demo data, then listens on port 5000).
   c) Open admin-web\index.html through a local server: run  python -m http.server 8080
      in the admin-web folder, then open http://localhost:8080

Demo logins (created when SEED_DEMO_DATA=true):
   Admin      admin@citybus.lk        Admin@123
   Conductor  conductor1@citybus.lk   Conductor@123
   Passenger  passenger@citybus.lk    Passenger@123
