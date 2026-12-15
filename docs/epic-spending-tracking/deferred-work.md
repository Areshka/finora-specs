
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: Переклад і обробка помилок API (зокрема 404) для видалення операції, видалення категорії й скасування імпорту.
  evidence: ці дії йдуть через типовий `handleApiError` з англійським «Error»; після 404 діалог лишається, список застарілий.
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: Кількість операцій у діалозі видалення категорії береться з англійського тексту 409; при єдиній категорії вибір порожній.
  evidence: `parseHeldOperations` розбирає «holds N operations»; зміна тексту на бекенді зламає REQ-09 (unverified для зміни тексту).
- source_plan: `docs/epic-spending-tracking/tickets/story-a-person-corrects-operations-and-categories-frontend-plan.md`
  summary: Дата імпорту на сторінці «Імпорти» форматується на сервері без часового поясу користувача.
  evidence: `intl.formatDate` у серверному компоненті; перевірити, чи це помітно (unverified).
