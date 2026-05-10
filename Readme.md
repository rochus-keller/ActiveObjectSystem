# The ETH Active Object System — Multiboot Edition

This project migrates the ETH Active Object System (AOS / Bluebottle), release **2004-03-12**, to run natively on modern hardware and emulators, without the original Oberon Boot Loader (OBL). It follows the same approach successfully applied to the [Oberon System 3 Multiboot Edition](https://github.com/rochus-keller/oberonsystem3native), replacing the legacy boot infrastructure with standard existing bootloaders and a portable C99-based cross-compilation toolchain.

The system is written in **Active Oberon**, an extension of Oberon that adds monitor-based concurrency. The goal of this project is to preserve, understand, and evolve this technically fascinating operating system, which yet has received far less attention than it deserves, on contemporary hardware — without requiring legacy boot infrastructure.

---

## Background

The ETH Active Object System (AOS), later also known as Bluebottle, was the direct successor to Oberon System 3. It was developed at ETH Zürich and introduced monitor-based active objects as its core concurrency model. The last stable release, dated **March 12, 2004**, was [archived and retrieved from here](https://github.com/OberonSystem3/AOS_Bluebottle_Sources). The system should not be confused with the later A2 operating system, which was implemented by a different team in a different language and has a different focus.

Unlike the classic Oberon system, which assumed a single-core processor and made no provision for concurrent execution, AOS was designed from the ground up for multiprocessor systems, yet deliberately operates within a single, flat address space without relying on an MMU, a combination that maps naturally onto modern multicore microcontrollers such as the dual- and multi-core variants of the ESP32 series.

Key references:
- *The Active Object System — Design and Multiprocessor Implementation* (2002)
- *Using Oberon's Active Objects for Language Interoperability and Compilation* (2003)
- *Bluebottle: A Thread-safe Multimedia and GUI Framework for Active Oberon* (2005)

---

## Roadmap

- [x] Categorize and reorganize source files
- [ ] Modify kernel to support Multiboot, obsolete the original OBL assembler bootloader (WIP)
- [ ] Extend OP2 by the minimally required features to compile the system
- [ ] Migrate AosLinker to C99
- [ ] Boot inner core on x86 QEMU, extend to full system
- [ ] Redesign portable modules with inline assembler
- [ ] Migrate drivers from Oberon System 3 Raspi version
- [ ] Boot on Raspberry Pi Model 3B (QEMU + native)
- [ ] Boot on Raspberry Pi Zero 2 (native)
- [ ] Add OP2 RV32 backend
- [ ] Migrate drivers to Olimex ESP32-P4-PC
- [ ] Boot on Olimex ESP32-P4-PC

---

## Status

### 2026-05-09

- Copied all module source files [from here](https://github.com/OberonSystem3/AOS_Bluebottle_Sources), converted them to Latin-1
- Categorized modules, moved platform dependents to i386 folders; migrated build script from 2.3.7
- Inner core project with all modules linked into AosIDE.Bin; modifications so that OP2 v2.3.7 can compile it
- Modified AosBoot to get the config string from multiboot record; tests with aosbootlinker.c WIP

---

## Related Projects

| Project | Description |
|---|---|
| [Oberon System 3 Multiboot Edition](https://github.com/rochus-keller/oberonsystem3native) | Predecessor project — same approach applied to Oberon System 3 v2.3.7 |
| [OP2 Compiler](https://github.com/rochus-keller/op2) | Standalone C99 cross-compiler derived from OP2 v2.3.7 with x86 and ARMv7 backend |
| [ActiveOberon](https://github.com/rochus-keller/activeoberon) | Code analyzer, IDE and more required tools |

---

## License

The original AOS/Bluebottle source code is subject to the ETH Zürich license terms under which it was originally published. All modifications and additions in this project are provided under the same terms unless otherwise noted.
