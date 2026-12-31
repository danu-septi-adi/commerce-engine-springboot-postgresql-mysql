# Compastian Group — Commerce Engine (Spring Boot 21 + PostgreSQL + MySQL)

**[English](./README.md) · [Bahasa Indonesia](./README.id.md)**

Tiga layanan transaksi e-commerce untuk **Compastian Group**: `order` (`:8301`), `inventory` (`:8302`), dan `billing` (`:8303`, MySQL) dengan dokumentasi alur Saga Pattern untuk menjaga konsistensi antar-transaksi.

## Daftar Service

- `order` (`:8301`) — pembuatan dan status pesanan.
- `inventory` (`:8302`) — reservasi dan pengurangan stok.
- `billing` (`:8303`) — tagihan, riwayat pembayaran, dan status settlement (MySQL).

## Cara Menjalankan

### Opsi A — Dengan Docker
```bash
git clone https://github.com/danu-septi-adi/commerce-engine-springboot-postgresql-mysql.git
cd commerce-engine-springboot-postgresql-mysql
docker network create compastian_mesh
docker compose up -d --build
```

### Opsi B — Tanpa Docker (Java 21 & Maven)
Masuk ke subfolder service (misal `order/`), lalu jalankan `mvn spring-boot:run`.

## Lisensi
MIT License © 2026 **Danu Septi Adi (Compastian Group)**.
