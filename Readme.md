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
- [x] Modify kernel to support Multiboot, obsolete the original OBL assembler bootloader (WIP)
- [x] Extend OP2 by the minimally required features to compile the system
- [x] Migrate AosLinker to C99
- [x] Boot inner core on x86 QEMU
- [ ] Extend QEMU to full system (WIP)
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

### 2026-07-13

What a journey! What looked like a decently quick patch in the beginning turned into a multi-week on/off adventure. I started with a fork of
the multibootlinker tool and the OP2 version I used for the Oberon System 3 project, assuming "sufficient" compatibility with the
AOS OP2 version after an initial review of the code. The overarching goal was to replace the original AOS real-mode assembler 
bootloader (OBL) with the aosbootlinker so the OS could be booted directly via QEMU’s -kernel flag. 

But my OP2 version injected a 4-byte guard word (for the old SELF pointer) into the code section, offsetting all code-relative addresses (jump tables, 
SysFixes, proc variables) by 4 bytes. This caused cascading crashes until a provisoric +4 patch was added to the linker, and eventually a compatibility 
--aos compiler flag to generate a compatible constant section. 

The aosbootlinker had to perfectly emulate the AOS memory allocator. If a single block tag, type descriptor, or array header was off by one byte, the 
AOS sweep phase would read garbage and triple-fault. Getting the C code to output exact AOS-compliant type descriptors (with proper sentinels and 
ProtTypeBit flags) was a painstaking trial-and-error process.

The "Protected Object" memory corruption was the hardest bug of the entire project. The system kept crashing with "queue corruption" in AosActive.Get. 
It eventually turned out that the aosbootlinker wasn't patching NewRec -> NewProtRec for protected objects imported from other modules (like AosFS importing
AosKernel.FinalizedCollection). Because they were allocated without the 48-byte protected header, calling Unlock caused the kernel to write into adjacent 
memory (overwriting type descriptors).

The Oberon System initialized the display buffer in the V86 module relying on real-mode VESA BIOS calls; AOS instead moved all these call to the OBL and assembler.
Instead of migrating V86.Mod, a native AosDisplayVBE.Mod driver directly configures QEMU's DISPI registers via PCI BAR0 to set a 
framebuffer entirely in 32-bit protected mode.

Now, finally, the system boots and the display driver is dynamically loaded from the emulated drive. Next I try to run the included Oberon System on top of AOS.

### 2026-07-18

The classic Oberon System boots. Not many changes were necessary for this. I had to add the Oberon System support files to rootfs, include
some more modules into the build and add some more commands to the config string, such as keyboard and mouse install and call of System.Init.
See screenshot. This is not yet the Bluebottle Window Manager, but we directly boot into the Oberon System

![Oberon System on AOS](http://software.rochus-keller.ch/classic_oberon_system_on_aos.png)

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
