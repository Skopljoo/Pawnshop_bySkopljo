# pawnshop

Advanced, ultra-optimized, and production-ready FiveM Pawn Shop script tailored exclusively for modular asset interaction ecosystems utilizing **Qbox** or **QB-Core** along with **Ox Inventory** or **QB-Inventory**.

## Features

- **Framework Auto-Detection**: Zero configuration needed to swap between Qbox and standard QB-Core installations.
- **Inventory Abstractor Engine**: Intelligently handles item searches, validations, and reduction states across modern custom inventories seamlessly.
- **Server-Side Verification**: Complete protection against runtime alterations, parameter/pricing injection, and client quantity exploits.
- **Ox Lib Integration**: High performance UI elements via customizable context sheets and text interfaces.
- **Discord Webhook Support**: Full server logging metrics containing specific transactional event details.

## Dependencies

Make sure the following dependencies are installed and running on your server build:
- [ox_lib](https://github.com/overextended/ox_lib)
- Optionally: `ox_target` or `qb-target`

## Installation

1. Drag and drop the `pawnshop` folder into your server's `resources` directory.
2. Open your server startup initialization configuration profile (`server.cfg`).
3. Add the execution baseline entry:
```cfg
   ensure pawnshop