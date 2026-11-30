# 0008. Handle feedback and support through GitHub only

- Status: Accepted
- Date: 2026-11-30

## Context

The project is run by one person who wants to keep direct support work to a minimum. Feedback should be public, searchable, and in one place.

## Decision

- Bugs and feature requests go to GitHub Issues, with templates for both.
- Setup questions go to GitHub Discussions.
- The app has a **Give feedback** menu item that opens a new issue with the app and macOS versions filled in.
- The App Store support URL points to the support page on xhomemenue.com, which links to GitHub Issues.
- There is no email support.

## Consequences

- Users find answers to known problems themselves.
- Contributors can pick up issues labeled `good first issue`.
- Users without a GitHub account need one to give feedback.
