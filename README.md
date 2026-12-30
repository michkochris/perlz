# 🐪 perlz — Clean-Room Multi-Threaded Micro-Perl Runtime

**A clean-room, multi-threaded micro-Perl systems runtime built in strict ANSI C89 on Layer 0 `arch-utils`.**

[![Libc: musl static](https://img.shields.io/badge/Libc-musl%20static-06b6d4?style=flat-square&labelColor=f1f5f9)](https://musl.libc.org/)
[![Standard: ANSI C89 / C90](https://img.shields.io/badge/Standard-ANSI%20C89%20%2F%20C90-0284c7?style=flat-square&labelColor=f1f5f9)](https://en.wikipedia.org/wiki/ANSI_C)
[![Dependencies: Zero](https://img.shields.io/badge/Dependencies-Zero-94a3b8?style=flat-square&labelColor=f1f5f9)](#5--architecture-stack)
[![License: GPLv3 Platinum Shield](https://img.shields.io/badge/License-GPLv3%20Platinum%20Shield-d4af37?style=flat-square&labelColor=f1f5f9)](https://www.gnu.org/licenses/gpl-3.0)

> [!TIP]
> **Status:** Active Architecture Specification & Repository Reservation (GPLv3 — 100% Clean-Room)  
> **Timeline:** `perlz` implementation will be started **just as soon as we need more complicated lexing and parsing in `arch-utils` Layer 0** (building directly on the ongoing `ccc` multi-language lexing/parsing foundation).  
> **Ecosystem:** Part of the `omnivault` / `arch-utils` zero-dependency static `musl` Linux stack  
> **Target:** Static `musl` standalone binary + embeddable C89/C++20 runtime library

---

🧱 **Layer 0 Systems Archetype:** Built directly atop **`arch-utils`** (`libarchutils.a`), `perlz` inherits a zero-dependency, pure ANSI C89 bedrock: zero-copy `utility_slice` views, O(1) `utility_arena` memory lifetimes and monotonic string interning, uniform `file:line:col` diagnostics (`utility_diag_t`), a ReDoS-proof Pike VM regex engine (`utility_regex`), Pratt expression evaluation (`utility_expr`), and clean-room codecs & PQC TLS 1.3 networking.

🤍 **White-Hat Precision (Blue · Cyan · White · Silver · Gold):** Zero external shared libraries (`libz`, `liblzma`, `libzstd`, `libcurl`, `libssl`, `libpcre`), zero `<ctype.h>` locale leakage, strict `-std=c89 -Wall -Wextra -Wpedantic -Werror -Wshadow -Wundef`, ASan + UBSan + TSan clean, and verified `nm -u` symbol hygiene across every object file.

🛡️ **GPLv3:** is the platinum shield of open source software and freedom—turning code into a permanent public asset that protects builders and users from patent warfare and locked-down hardware.

💎 **Gemini AI Architect:** Designed and architected with **Gemini** as the preferred primary AI coding agent, maintaining a pristine flat C89 source tree and rock-solid `extern "C"` C++20 ABI contracts (`omni_guard.h`).

---

## 🔮 1. What `perlz` Is (and How It Differs from Perl 5)

`perlz` is **not** a Perl 5 clone and does not aim for Perl 5 XS/CPAN binary compatibility. In spirit and footprint, it is closer to **`microperl`**: a compact, self-contained core Perl language engine stripped of decades of legacy baggage, then supercharged with the verified **Layer 0 `arch-utils`** systems floor.

Instead of relying on external shared libraries or sprawling module trees, `perlz` ships out of the box with clean-room, zero-dependency primitives for the real work systems engineers actually use Perl for:

* ⚡ **Linear-Time Regex (`utility_regex`)**: Thompson NFA / Pike VM engine powering `=~`, `!~`, `m//`, `s///`, and `$0..$15` capture groups—immune to catastrophic ReDoS backtracking and independent of glibc/musl `<regex.h>` quirks.
* 📦 **Native Compression Codecs**: Built-in streaming **DEFLATE/GZIP**, **XZ/LZMA2**, and **RFC 8878 ZSTD** directly accessible from core intrinsics with zero `-lz`, `-llzma`, or `-lzstd`.
* 🌐 **Clean-Room Networking & TLS 1.3**: Built-in HTTP state machine and clean-room **TLS 1.3** (with hybrid **ML-KEM-768** post-quantum key exchange) for self-contained rescue and automation scripts.
* 🔍 **Bounded Diff & Confined Patch (`utility_diff`)**: Native Myers unified diffing and symlink-confined patch application.
* 🧊 **Zero-Dependency Static Footprint**: Compiles to a single static `musl` binary that runs on rescue media, minimal containers, CLFS builds, and air-gapped Linux hosts.

---

## 🧵 2. Multi-Threaded From the Gate (No `ithreads` Cloning)

Perl 5 bolted concurrency onto a single-threaded 1987 runtime, forcing `ithreads` to deep-clone entire interpreter states per thread—slow to spawn, heavy in RAM, and brittle across extensions.

`perlz` designs **first-class multi-threading into the VM architecture from day one**, exploiting the immutability guarantees already locked in Layer 0 `arch-utils`:

1. **Read-Only Shared Program Artifacts (Zero Lock Contention)**  
   Compiled bytecode chunks, constant pools, interned identifier tables (`utility_intern_t`), and compiled regex programs (`utility_regex_t`) are **strictly immutable** once compiled. Any number of worker threads execute against the same compiled program and regexes simultaneously with zero mutexes.
2. **Thread-Local Execution Contexts & Bump Arenas**  
   Every worker thread owns its own isolated `utility_arena_t` heap/scratch region, scalar value stack, and mutable `utility_regex_ctx_t` execution state. There is no global interpreter lock (GIL), no shared mutable thread-unsafe globals, and no stop-the-world GC pauses across threads.
3. **Explicit Channels & Bounded Message Passing**  
   Data moves between threads through explicit, bounded message queues and immutable slice handoffs (`utility_slice_t`) rather than implicit shared mutable scalars—preventing data races by construction while keeping thread creation lightweight enough for parallel log scanning, concurrent network fetches, and parallel compression pipelines.

---

## ⚙️ 3. Systems Engineering, FFI & Compiler Optimization Goals

`perlz` is engineered as a serious, measurable systems-language runtime rather than a toy tree-walking interpreter:

* **Strict ANSI C89 Core Floor**: Core lexer, parser, bytecode emitter, VM loop, and runtime primitives obey `-std=c89 -D_POSIX_C_SOURCE=200809L -Wall -Wextra -Wpedantic -Werror -Wshadow -Wundef`, with zero `<ctype.h>` locale leakage and zero external library dependencies.
* **C++20 `extern "C"` FFI Boundary (`omni_guard.h`)**: All public VM structs, thread handles, and value layouts use fixed-width fields verified by compile-time C++20 `static_assert` size and alignment locks, allowing clean `noexcept` embedding inside Layer 1 `omnivault` and optional C++20 upper-tier modules.
* **Bytecode VM & Optimization Pipeline**:
  * **Arena-Backed AST & IR Lowering**: Single-shot allocation and deterministic teardown via `utility_arena_t` with hard `UTILITY_ERR_SEC_BOMB_CAP` memory ceilings.
  * **Compile-Time Passes**: Constant folding (backed by `utility_expr`), regex pre-compilation into immutable Pike VM bytecode, interned symbol IDs (`utility_sym_id_t`) for O(1) variable/hash dispatch, and dead-code elimination.
  * **Compact Value Representation**: Tagged scalar representation minimizing heap indirection for integers, floats, slices, arrays, and hashes, paired with cache-friendly flat bytecode dispatch tuned for `-O3` Clang/GCC codegen.
* **Fail-Closed Verification**: Deterministic plain-text proof harnesses, AddressSanitizer + UndefinedBehaviorSanitizer (`ASan`/`UBSan`) gates, ThreadSanitizer (`TSan`) concurrency gates, and `nm -u` symbol purity audits.

---

## 📜 4. Core Language Scope (`microperl`-Aligned)

| Layer | Planned Capabilities |
| :--- | :--- |
| **Core Data Types** | Scalars (`$x`), arrays (`@a`), hashes (`%h`), references, lexical scoping (`my`), strict-by-default semantics |
| **Control Flow** | `if`/`elsif`/`else`/`unless`, `while`/`until`/`for`/`foreach`, `last`/`next`/`redo`, `sub` routines, closures |
| **Text & Regex** | First-class `=~`, `!~`, `m//`, `s///`, `tr///`, `split`, `join`, `chomp`, `$0..$15` captures via Layer 0 Pike VM |
| **Concurrency** | Native `spawn`, thread pools, bounded channels, atomic counters, thread-local arenas |
| **Layer 0 Intrinsics** | Built-in `gzip`/`xz`/`zstd` streams, SHA-256/hashing, HTTP/TLS 1.3 fetch, Myers `diff`/`patch`, fast file I/O |

**Intentional Non-Goals:** Perl 5 XS C-API compatibility, CPAN dynamic binary module loading, legacy global punctuation-variable sprawl, and backtracking PCRE/glibc regex semantics.

---

## 🏛️ 5. Architecture Stack

```text
┌──────────────────────────────────────────────────────────────────────┐
│                  perlz CLI & Embeddable Runtime                      │
│   Thread Pool Scheduler · Bounded Channels · microperl Core Stdlib   │
├──────────────────────────────────────────────────────────────────────┤
│              perlz Compiler Front-End & Bytecode VM                  │
│   AST -> Constant Fold / Opt Passes -> Immutable Bytecode Chunks     │
│   Thread-Local Arenas & Tagged Scalar Stacks (Zero GIL)              │
├──────────────────────────────────────────────────────────────────────┤
│       extern "C" + C++20 static_assert ABI Guard (omni_guard.h)      │
├──────────────────────────────────────────────────────────────────────┤
│              Layer 0 arch-utils (Pure ANSI C89 · musl)               │
│  utility_slice · utility_arena · utility_lexer · utility_expr        │
│  utility_regex (Pike VM) · utility_diff · utility_hashtable          │
│  DEFLATE / XZ / ZSTD · HTTP FSM · TLS 1.3 + ML-KEM-768               │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 🛡️ License

Copyright (C) 2026 Christopher Michko

This program is free software: you can redistribute it and/or modify it under the terms of the **GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version**.

See the [LICENSE](LICENSE) file for the full text.
