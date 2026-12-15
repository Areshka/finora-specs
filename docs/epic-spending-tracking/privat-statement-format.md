# PrivatBank statement export

Observed in two exports from November 2026. No real operations are stored here; tests use made-up files with this layout.

- File: `.xlsx`, one sheet named `Виписки`, without a default cell style.
- Row 1: title `Історія операцій за період DD.MM.YYYY - DD.MM.YYYY`.
- Row 2: headers. Operations follow, newest first. All cell values are text.
- One file can hold several cards.

| Column | Content |
|---|---|
| `Дата` | `DD.MM.YYYY HH:MM:SS` |
| `Категорія` | the bank's category |
| `Картка` | masked number, `4149 **** **** 0000`; can be empty |
| `Опис операції` | payee or purpose; utility payments carry a long comment with personal data |
| `Сума в валюті картки` | signed; negative is money out |
| `Валюта картки` | `UAH` |
| `Сума в валюті транзакції` | unsigned |
| `Валюта транзакції` | can differ, for example `USD` |
| `Залишок на кінець періоду` | balance |
| `Валюта залишку` | `UAH` |

## Payee in the description

Some payments, utilities among them, read `<payee>. Коментар: <free text>`, for example `ТОВ Приклад. Коментар: Oplata za posluhy o/r 000000`. The part before `. Коментар:` names the payee; the comment holds personal data and can change. A payment by requisites can have a generic payee such as `Комунальні платежі`.

## Own-card transfers

Both sides appear when both cards are in the file.

- Out: category `Переказ на свою картку`, description `На свою картку *0000`.
- In: category `Зарахування зі своєї картки`.

## Other categories seen

- Money in: `Зарахування`, `Зарахування переказу`.
- Cash: `Зняття готівки`.

| Bank category | Starting category the owner used |
|---|---|
| `Супермаркети та продукти` | Продукти |
| `Аптеки` | Здоров'я та аптека |
| `АЗС`, `Авто` | Автомобіль |
| `Освіта`, `Медичні послуги`, `Книги та канцтовари` | Дитина |
| `Ресторани, кафе, бари`, `Розваги` | Розваги та відпочинок |
| `Комуналка та Інтернет`, `Поповнення мобільного` | Інтернет та зв'язок |
| `Цифрові товари` | Підписки |
| `Краса` | Краса та догляд |
| `Дім та ремонт` | Дім та побут |
| `Тварини` | Тварини |
| `Кредити` | Кредити / Борги |

`Перекази`, `Платежі за реквізитами`, `Послуги` and `Зняття готівки` map to no single category.
