# Nested Macro Implementation Plan

**Goal:** Assemble reusable macros without duplicate recordings.
**Architecture:** ID references in stored steps; validated DAG; streaming synchronous playback; existing modal and bridge conventions.
**Tech stack:** AHK v2, WebView2, HTML/CSS/JS.
**Spec:** docs/superpowers/specs/2026-12-19-nested-macros-design.md

1. Add failing UI tests for scope, dependency cycles, duration, keyless transfers, and call rows; add native core tests for encoding, optional bindings, cycle/deletion/copy validation and planned counts.
2. Implement domain validation, versioned storage and atomic copy remapping in Profiles/Storage/Hotkeys. Run core/contract tests where supported.
3. Implement nested playback with one root guard and preflight, accurate root step progress, scoped layout and held-key cleanup.
4. Implement editor bridge and picker UI including creation, optional key and navigation. Run interface and responsive layout tests.
5. Update RU/EN documentation, review diff, run all available tests; do not publish or change the release manifest until Windows tests pass.
