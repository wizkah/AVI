//! Acroamatic Vril Impostator (AVI) – Kern.
//!
//! Schichten (Abhängigkeiten zeigen nur nach innen):
//! `infrastructure` → `application` → `domain`.

pub mod application;
pub mod domain;
pub mod infrastructure;
