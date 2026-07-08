---
github: 'https://github.com/phanphuong1512/grab-clone/issues/6'
---
# Epic: Grab Super-App

## Metadata
- **Slug:** grab-superapp
- **Status:** in-progress
- **Total Tasks:** 13
- **Tech:** Flutter + Go + PostgreSQL + Redis

## Task List

| # | Task | Status | Depends On | Parallel |
|---|------|--------|------------|----------|
| 001 | Backend Foundation & Auth | open | — | false |
| 002 | Payment & Wallet | open | 001 | true |
| 003 | GrabRide Service | open | 001 | true |
| 004 | GrabFood Service | open | 001 | true |
| 005 | GrabExpress Service | open | 001 | true |
| 006 | GrabMart Service | open | 001 | true |
| 007 | GrabHotel Service | open | 001 | true |
| 008 | Shared Services | open | 001 | true |
| 009 | Admin Service & Dashboard | open | 002-008 | false |
| 010 | Flutter Customer App | open | 002-008 | true |
| 011 | Flutter Driver App | open | 003-006 | true |
| 012 | Flutter Merchant App | open | 004, 006, 007 | true |
| 013 | Flutter Admin App | open | 009 | false |
