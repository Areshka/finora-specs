- source_plan: `docs/epic-sign-in-and-sign-up/tickets/story-a-new-person-signs-up-and-confirms-their-email-plan.md`
  summary: An account left unconfirmed for more than 15 minutes cannot be entered until sign-in and session refresh (story 2) exist.
  evidence: The only access token comes from sign-up; `refreshJWTToken` in the web app always rejects, sign-in is still a mock and a second sign-up answers "already registered".

- source_plan: `docs/epic-sign-in-and-sign-up/tickets/story-a-returning-person-signs-in-stays-signed-in-and-signs-out-plan.md`
  summary: Update `finora-frontend/.agents/skills/fe-api/references/auth.md` for session renewal, polling and server sign-out.
  evidence: It still says an expired token tries `refreshJWTToken` (TODO implementation); that function is gone.

- source_plan: `docs/epic-sign-in-and-sign-up/tickets/story-a-person-recovers-a-forgotten-password-plan.md`
  summary: Show a message when a new password is longer than 50 characters, on sign-up and on password reset.
  evidence: Both forms use `z.string().max(50)` without a message and no `FormMessage` under the password field, so submit is blocked while every hint is green.

- source_plan: `docs/epic-sign-in-and-sign-up/tickets/story-a-person-signs-in-with-google-plan.md`
  summary: Add the Google provider to `finora-frontend/.agents/skills/fe-api/references/auth.md`.
  evidence: It names only the Credentials provider; `auth.ts` now also has Google, a `signIn` callback that exchanges the ID token with the API, and custom `pages`.
