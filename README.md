# Yauctor

Mobile app that helps people think through life decisions with a digital twin and AI simulations.

## What it does

- **Digital twin:** a profile built from a questionnaire and daily check-ins
- **Simulations:** compare possible scenarios, such as changing career or starting a company
- **Journeys:** keep decisions and their branches in one place
- **Diary and calendar:** daily reflections and events
- **AI assistant:** chat that can also start a simulation or add a diary entry

**Status:** prototype. Simulation results are AI-generated estimates, not predictions. The interface is mostly in Russian.

## Stack

Flutter, Dart, Riverpod, Supabase, OpenRouter

## Run

```bash
mkdir -p assets
cp .env.example assets/.env   # add your keys
flutter pub get
flutter run
```

You need your own Supabase project. The database schema is not included in this repository.
