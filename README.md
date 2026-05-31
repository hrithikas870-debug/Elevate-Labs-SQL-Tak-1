# 🛒 E-Commerce Database Schema — SQL Developer Internship Task 1

## 📌 Domain: E-Commerce

A fully normalised relational database for an e-commerce platform covering customers, products, orders, payments, and reviews.

---

## 🗂️ Tables

| Table | Description |
|---|---|
| `customers` | Registered users |
| `addresses` | Delivery addresses (many per customer) |
| `categories` | Product categories |
| `products` | Product catalogue |
| `orders` | Customer orders |
| `order_items` | Line items within an order (junction table) |
| `payments` | Payment record per order |
| `reviews` | Customer product reviews |

---

## 🔗 Relationships

- **customers → addresses** — One-to-Many (1:N)
- **customers → orders** — One-to-Many (1:N)
- **orders → order_items** — One-to-Many (1:N)
- **products → order_items** — One-to-Many (1:N)  *(Many-to-Many via junction)*
- **orders → payments** — One-to-One (1:1)
- **products → reviews** — One-to-Many (1:N)
- **customers → reviews** — One-to-Many (1:N)

---

## ⚙️ How to Run

```bash
mysql -u root -p < schema.sql
```

Or paste the contents of `schema.sql` into MySQL Workbench / pgAdmin / SQLiteStudio and execute.

---

## 🧠 Key Concepts Applied

| Concept | Where Used |
|---|---|
| **Primary Key** | Every table has a surrogate PK (`AUTO_INCREMENT`) |
| **Foreign Key** | Links orders→customers, order_items→products, etc. |
| **Composite Key** | `order_items(order_id, product_id)` |
| **UNIQUE constraint** | `customers.email`, `reviews(product_id, customer_id)` |
| **CHECK constraint** | `price >= 0`, `rating BETWEEN 1 AND 5` |
| **ENUM** | `orders.status`, `payments.method` |
| **Normalization** | 3NF — no transitive dependencies, no repeating groups |

---

## 📊 ER Diagram

See `er_diagram.png` in this repository.

---

## 🗒️ Interview Q&A

**1. What is normalization?**  
The process of organising a database to reduce redundancy and improve data integrity. Common normal forms: 1NF, 2NF, 3NF.

**2. Primary vs Foreign Key?**  
A primary key uniquely identifies each row in its own table. A foreign key is a column that references a primary key in another table to enforce referential integrity.

**3. What are constraints?**  
Rules applied to columns — PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK, DEFAULT.

**4. What is a surrogate key?**  
An artificial key (usually AUTO_INCREMENT integer) with no business meaning, used purely for unique row identification.

**5. How do you avoid data redundancy?**  
Through normalization — breaking data into related tables so each fact is stored only once.

**6. What is an ER diagram?**  
Entity-Relationship diagram — a visual representation of entities, their attributes, and the relationships between them.

**7. Types of relationships in DBMS?**  
One-to-One (1:1), One-to-Many (1:N), Many-to-Many (M:N — resolved via a junction table).

**8. Purpose of AUTO_INCREMENT?**  
Automatically generates a unique integer for each new row, commonly used for surrogate primary keys.

**9. Default storage engine in MySQL?**  
InnoDB — supports transactions, foreign keys, and row-level locking.

**10. What is a composite key?**  
A primary key made up of two or more columns that together uniquely identify a row (e.g., `order_items(order_id, product_id)`).
