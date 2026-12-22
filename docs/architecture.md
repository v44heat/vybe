# Architecture
Flutter (Riverpod, GoRouter, Dio) calls the Express REST API, which is the only thing that talks to PostgreSQL.
`lib/core` holds theme, network and storage; `lib/features/<name>` holds each feature. Folders are added when a feature needs them.
