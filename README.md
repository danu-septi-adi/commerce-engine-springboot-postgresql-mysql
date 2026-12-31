# Compastian Group — Commerce Engine (Java 21 + Spring Boot + PostgreSQL + MySQL)

**[English](./README.md) · [Bahasa Indonesia](./README.id.md)**

![Java](https://img.shields.io/badge/Java-21-007396?logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3-6DB33F?logo=springboot&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?logo=postgresql&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Multi--Container-2496ED?logo=docker&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

Core transactional commerce suite for **Compastian Group** — **3 isolated Java 21 Spring Boot services** handling Orders, Inventory reservations, and Billing/Invoices across **PostgreSQL** and **MySQL**, designed with **Saga Pattern** compensation to integrate seamlessly with **Next.js Marketfront (`:3000`)**, **NestJS Catalog (`:8201`)**, **ERP Core (`:8101–:8105`)**, and **ASP.NET Core Reporting (`:8701`)**.

---

## Services

| Service | Port | Database | Domain |
|---|---|---|---|
| `order/` | `8301` | PostgreSQL (`order_db`) | Checkout, order lifecycle & Saga orchestration |
| `inventory/` | `8302` | PostgreSQL (`inventory_db`) | Stock levels, reservation & release compensation |
| `billing/` | `8303` | MySQL (`billing_db`) | Invoices, payment state & settlement records |

---

## Business Process Flow

```mermaid
flowchart LR
    Buyer(["Customer (Next.js :3000)"]) -->|"Checkout + Idempotency Key"| ORD["Spring Boot Order (:8301)<br/>PostgreSQL order_db"]
    CAT["NestJS Catalog (:8201)"] -.->|"Validate SKU & Price"| ORD
    ORD -->|"1. Reserve Stock"| INV["Spring Boot Inventory (:8302)<br/>PostgreSQL inventory_db"]
    ORD -->|"2. Create Invoice & Charge"| BIL["Spring Boot Billing (:8303)<br/>MySQL billing_db"]
    ORD --> MQ[["RabbitMQ Events"]]
    MQ --> RPT["ASP.NET Core Reporting (:8701)"]
    MQ --> AI["FastAPI AI Analytics (:8404)"]
    ERP["Laravel ERP Core (:8101–:8105)"] -.->|"Identity / Customer / CRM"| ORD
```

### System Data Handling Workflow (Saga Pattern)

```mermaid
sequenceDiagram
    actor Buyer as Customer
    participant ORD as Order Service (:8301)
    participant INV as Inventory Service (:8302)
    participant BIL as Billing Service (:8303)
    participant MQ as RabbitMQ

    Buyer->>ORD: POST /orders (Idempotency-Key)
    ORD->>ORD: Save Order (PENDING) + Outbox Event (order_db)
    ORD->>INV: Reserve Stock (atomic update)
    INV-->>ORD: Reservation CONFIRMED
    ORD->>BIL: Charge Invoice (billing_db)
    alt Payment Succeeded
        BIL-->>ORD: PAID
        ORD->>ORD: Mark Order CONFIRMED
        ORD-->>MQ: Publish OrderConfirmed -> Reporting & AI Analytics
        ORD-->>Buyer: 201 Created (CONFIRMED)
    else Payment Failed (Saga Compensation)
        BIL-->>ORD: FAILED
        ORD->>INV: Compensate: Release Stock Reservation
        ORD->>ORD: Mark Order CANCELLED
        ORD-->>MQ: Publish OrderCancelled
        ORD-->>Buyer: 402 Payment Failed (Stock Released)
    end
```

---

## Setup Tutorial

### Option A — With Docker (Recommended)

**Prerequisites:** Docker Desktop / Docker Engine + Compose v2, `postgres` & `mysql` on `compastian_mesh`.

```bash
git clone https://github.com/danu-septi-adi/commerce-engine-springboot-postgresql-mysql.git
cd commerce-engine-springboot-postgresql-mysql
docker network create compastian_mesh 2>/dev/null || true
docker compose up -d --build
```

### Option B — Without Docker (Local Java 21 + Maven Wrapper)

**Prerequisites:** JDK `21+`, PostgreSQL `16` / MySQL `8.0`.

```powershell
# Order Service (port 8301)
cd order
.\mvnw.cmd spring-boot:run

# Inventory Service (port 8302)
cd ..\inventory
.\mvnw.cmd spring-boot:run

# Billing Service (port 8303)
cd ..\billing
.\mvnw.cmd spring-boot:run
```

## License

Released under the **[MIT License](./LICENSE)** © 2026 **Danu Septi Adi (Compastian Group)**.
