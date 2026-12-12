- source_plan: `docs/epic-sign-in-and-sign-up/tickets/story-a-new-person-signs-up-and-confirms-their-email-plan.md`
  summary: An account left unconfirmed for more than 15 minutes cannot be entered until sign-in and session refresh (story 2) exist.
  evidence: The only access token comes from sign-up; `refreshJWTToken` in the web app always rejects, sign-in is still a mock and a second sign-up answers "already registered".
