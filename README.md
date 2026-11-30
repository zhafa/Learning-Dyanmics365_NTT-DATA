# Learning Dynamics 365 Business Central — NTT DATA (MagangHub)

A hands-on learning repository documenting exercises, mini-projects, and technical explorations in **Microsoft Dynamics 365 Business Central** development using **Application Language (AL)** as part of the **MagangHub (Kemnaker)** internship program at **NTT DATA**.

## Program Overview

- **Program:** MagangHub — Kementerian Ketenagakerjaan (Kemnaker)
- **Host Company:** NTT DATA
- **Focus Area:** Microsoft Dynamics 365 Business Central Customization & AL Development

## Tech Stack & Environment

- **ERP Platform:** Microsoft Dynamics 365 Business Central (Sandbox)
- **Language:** Application Language (AL)
- **IDE & Tooling:** Visual Studio Code, AL Language Extension, Business Central Event Recorder
- **Version Control:** Git & GitHub

## Core Topics & Curriculum

### 1. AL Language Fundamentals

- Pascal-inspired syntax structure, variable declarations (`var`), and naming conventions.
- Core data types: `Code`, `Text`, `Integer`, `Decimal`, `Boolean`, `Date`, and `Enum`.
- Assignment (`:=`) vs. comparison (`=`) operators, conditional statements (`if...else`, `case`), and iterative loops (`repeat...until`, `for`).

### 2. Business Central Application Objects

- **Tables & TableExtensions:** Creating custom relational tables, primary keys, field validations, and extending standard Business Central entities.
- **Pages & PageExtensions:** Designing Card and List pages, structuring field groups, and adding custom page actions.
- **Enums:** Defining reusable enumerated types for status tracking and categorization.
- **Codeunits:** Structuring modular business logic with `OnRun` triggers, parameterized procedures, local variables, and return types.

### 3. Record Manipulation & Data Querying

- Filtering and iterating datasets using `SetRange`, `SetFilter`, `FindSet`, `FindFirst`, `IsEmpty`, and `Next()`.
- Transactional operations (`Insert`, `Modify`, `Delete`) and interactive user feedback (`Message`, `Error`, `Confirm`).

### 4. Event-Driven Architecture

- Subscribing to standard business logic via `[EventSubscriber]` attributes (`OnAfterValidateEvent`, `OnBeforeDeleteEvent`).
- Comparing current and previous record states using `Rec` and `xRec`, and discovering integration events via the **Event Recorder**.

## Getting Started

1. **Clone the repository:**
    ```bash
    git clone [https://github.com/zhafa/Learning-Dyanmics365_NTT-DATA.git](https://github.com/zhafa/Learning-Dyanmics365_NTT-DATA.git)
    cd Learning-Dyanmics365_NTT-DATA
    ```
2. **Open in Visual Studio Code:**
   Ensure the **AL Language** extension is installed.
3. **Configure Sandbox & Download Symbols:**
   Configure your `.vscode/launch.json` to connect to your Business Central Sandbox instance, then run **`AL: Download Symbols`** from the Command Palette (`Ctrl+Shift+P`).
4. **Build & Publish:**
   Press `Ctrl+Shift+B` to compile the `.app` package and `F5` (or `Ctrl+F5`) to publish and test in Business Central.

## Author

**Zhafa Anbiya Ananta Farrel**  
MagangHub Kemnaker Intern — NTT DATA  
GitHub: [@zhafa](https://github.com/zhafa)  
LinkedIn: [Here!](https://www.linkedin.com/in/zhafa-anbiya/)
