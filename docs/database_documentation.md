# Документация базы данных

СУБД: PostgreSQL 14+ (проверено на 16). 15 таблиц. Схема: `erd.png`.

| Таблица | Назначение | Строк |
|---|---|---:|
| `registration_sources` | Источники регистрации клиентов | 6 |
| `customer_segments` | Клиентские сегменты по сумме покупок | 4 |
| `customers` | Клиенты | 600 |
| `customer_addresses` | Адреса доставки | 689 |
| `categories` | Категории товаров | 8 |
| `products` | Товары | 49 |
| `discounts` | Условия скидок | 8 |
| `coupons` | Промокоды | 8 |
| `orders` | Заказы | 1605 |
| `order_items` | Позиции заказов | 2684 |
| `payments` | Платежи | 1605 |
| `reviews` | Отзывы | 552 |
| `returns` | Возвраты | 81 |
| `return_items` | Позиции возвратов | 81 |
| `customer_activity` | Действия клиентов на сайте | 5124 |

## registration_sources

Источники регистрации клиентов.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| source_id | integer | PK | да | Идентификатор |
| source_name | varchar(50) |  | да | Название источника |
| channel_type | varchar(20) |  | да | Тип канала |

## customer_segments

Клиентские сегменты по сумме покупок.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| segment_id | integer | PK | да | Идентификатор |
| segment_name | varchar(30) |  | да | Название |
| min_total_spent | numeric(14,2) |  | да | Порог суммы покупок, ₸ |
| description | varchar(200) |  | нет | Описание |

## customers

Клиенты.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| customer_id | integer | PK | да | Идентификатор |
| first_name | varchar(50) |  | да | Имя |
| last_name | varchar(50) |  | да | Фамилия |
| email | varchar(120) |  | да | Email (уникальный) |
| phone | varchar(20) |  | нет | Телефон |
| gender | char(1) |  | нет | Пол: M / F |
| birth_date | date |  | нет | Дата рождения |
| registration_date | date |  | да | Дата регистрации |
| source_id | integer | FK → registration_sources | да | Откуда пришёл |
| segment_id | integer | FK → customer_segments | да | Сегмент |

## customer_addresses

Адреса доставки.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| address_id | integer | PK | да | Идентификатор |
| customer_id | integer | FK → customers | да | Клиент |
| city | varchar(50) |  | да | Город |
| street | varchar(120) |  | да | Улица и дом |
| postal_code | varchar(10) |  | нет | Индекс |
| is_default | boolean |  | да | Основной адрес |

## categories

Категории товаров.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| category_id | integer | PK | да | Идентификатор |
| category_name | varchar(60) |  | да | Название |
| description | varchar(200) |  | нет | Описание |

## products

Товары.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| product_id | integer | PK | да | Идентификатор |
| category_id | integer | FK → categories | да | Категория |
| product_name | varchar(120) |  | да | Название |
| brand | varchar(50) |  | да | Бренд |
| price | numeric(12,2) |  | да | Цена продажи, ₸ |
| cost | numeric(12,2) |  | да | Себестоимость, ₸ |
| is_active | boolean |  | да | Есть в продаже |

## discounts

Условия скидок.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| discount_id | integer | PK | да | Идентификатор |
| discount_name | varchar(80) |  | да | Название акции |
| discount_type | varchar(10) |  | да | percent / fixed |
| discount_value | numeric(12,2) |  | да | Размер: % или ₸ |
| start_date | date |  | да | Начало |
| end_date | date |  | да | Окончание |

## coupons

Промокоды.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| coupon_id | integer | PK | да | Идентификатор |
| discount_id | integer | FK → discounts | да | Условия скидки |
| coupon_code | varchar(30) |  | да | Код |
| min_order_amount | numeric(12,2) |  | да | Минимальная сумма заказа, ₸ |
| usage_limit | integer |  | да | Лимит применений |

## orders

Заказы.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| order_id | integer | PK | да | Идентификатор |
| customer_id | integer | FK → customers | да | Клиент |
| address_id | integer | FK → customer_addresses | да | Адрес доставки |
| coupon_id | integer | FK → coupons | нет | Промокод (может отсутствовать) |
| order_date | date |  | да | Дата заказа |
| status | varchar(15) |  | да | delivered / shipped / processing / cancelled |
| subtotal_amount | numeric(14,2) |  | да | Сумма до скидки, ₸ |
| discount_amount | numeric(14,2) |  | да | Скидка, ₸ |
| total_amount | numeric(14,2) |  | да | К оплате, ₸ |

## order_items

Позиции заказов.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| order_item_id | integer | PK | да | Идентификатор |
| order_id | integer | FK → orders | да | Заказ |
| product_id | integer | FK → products | да | Товар |
| quantity | integer |  | да | Количество |
| unit_price | numeric(12,2) |  | да | Цена за единицу на момент покупки, ₸ |

## payments

Платежи.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| payment_id | integer | PK | да | Идентификатор |
| order_id | integer | FK → orders | да | Заказ |
| payment_method | varchar(20) |  | да | kaspi / card / installment / cash |
| amount | numeric(14,2) |  | да | Сумма, ₸ |
| status | varchar(15) |  | да | paid / pending / cancelled |
| paid_at | date |  | нет | Дата оплаты |

## reviews

Отзывы.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| review_id | integer | PK | да | Идентификатор |
| customer_id | integer | FK → customers | да | Клиент |
| product_id | integer | FK → products | да | Товар |
| order_id | integer | FK → orders | да | Заказ |
| rating | integer |  | да | Оценка 1–5 |
| comment_text | varchar(300) |  | нет | Комментарий |
| review_date | date |  | да | Дата |

## returns

Возвраты.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| return_id | integer | PK | да | Идентификатор |
| order_id | integer | FK → orders | да | Заказ |
| return_date | date |  | да | Дата возврата |
| reason | varchar(100) |  | да | Причина |
| status | varchar(15) |  | да | approved / rejected |
| refund_amount | numeric(14,2) |  | да | Возвращённая сумма, ₸ |

## return_items

Позиции возвратов.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| return_item_id | integer | PK | да | Идентификатор |
| return_id | integer | FK → returns | да | Возврат |
| order_item_id | integer | FK → order_items | да | Позиция заказа |
| quantity | integer |  | да | Количество |

## customer_activity

Действия клиентов на сайте.

| Поле | Тип | Ключ | Обязательное | Описание |
|---|---|---|---|---|
| activity_id | integer | PK | да | Идентификатор |
| customer_id | integer | FK → customers | да | Клиент |
| activity_type | varchar(20) |  | да | login / view / add_to_cart / wishlist |
| product_id | integer | FK → products | нет | Товар (для входа пусто) |
| activity_date | date |  | да | Дата |

## Целостность данных

- Внешние ключи связывают все дочерние таблицы с родительскими. Удаление заказа каскадно удаляет его позиции, платежи, отзывы и возвраты.
- `UNIQUE`: email клиента, код промокода, названия сегментов, категорий и источников.
- `CHECK`: оценка 1–5, положительные цены и количество, допустимые статусы, `total_amount = subtotal_amount - discount_amount`.
- Индексы: по клиенту и дате заказа, по позициям заказа, по активности клиента.

## Нормализация

Схема приближена к 3НФ. Сознательные исключения: суммы в `orders` хранятся рассчитанными, `unit_price` фиксирует цену на момент покупки, `customers.segment_id` — вычисляемый сегмент (пересчитывается запросом из `05_case_update_delete.sql`).
