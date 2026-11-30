# CPU Scheduling Simulator (8086 Assembly)

An interactive console-based **CPU Scheduling Simulator** built from scratch in **16-bit 8086 Assembly Language** (compatible with **EMU8086** & **TASM**). This project bridges low-level Computer Architecture and Assembly programming with core Operating Systems process scheduling concepts.

---

## Project Vision & Architecture

Operating systems rely on CPU schedulers to determine the execution order of processes waiting in the ready queue. This simulator models how a CPU allocates execution time across multiple user-defined processes (assuming simultaneous arrival at $t = 0$), computing key performance metrics and presenting them in a structured console interface.

### Core Scheduling Formulas
For each process $P_i$:
- **Waiting Time ($WT$):** Total time a process spends waiting in the ready queue before execution:
  $$WT[i] = WT[i-1] + Burst[i-1] \quad (\text{with } WT[0] = 0)$$
- **Turnaround Time ($TAT$):** Total time elapsed from process submission to completion:
  $$TAT[i] = WT[i] + Burst[i]$$

---

## Current Implementation (Version 1)

The current release establishes the foundational architecture of the simulator and fully implements the **FCFS (First-Come, First-Served)** scheduling algorithm:

1. **Interactive Menu Interface:** Displays available scheduling options and captures user selection via DOS keyboard interrupts.
2. **Dynamic Process Input:** Accepts the number of processes ($N \in [1, 5]$) and iteratively reads individual **Burst Times** into a 1D memory array.
3. **FCFS Execution Engine:** Computes sequential **Waiting Times** and **Turnaround Times** in-place using indexed addressing (`SI`).
4. **Multi-Digit Numeric Rendering:** Implements a custom stack-based division routine (`PRINT_NUMBER`) capable of printing multi-digit decimal values (e.g., $\ge 10$) onto the DOS console.
5. **Formatted Output Table:** Displays aligned columns for `Process`, `Burst`, `Waiting`, and `Turnaround` metrics.

---

## Future Roadmap (Planned Enhancements)

The codebase is modularly structured to support upcoming incremental updates:
- [x] **Phase 1:** Core I/O architecture, array storage, multi-digit printing, and **FCFS** scheduling engine.
- [ ] **Phase 2:** Integrating a second scheduling algorithm (e.g., *SJF / Priority / Round Robin*) alongside the main menu.
- [ ] **Phase 3:** Computing **Average Waiting Time** and **Average Turnaround Time** using integer division (`DIV`), plus stricter input validation.
- [ ] **Phase 4:** Adding an ASCII **Gantt Chart** timeline visualization and a program restart loop (`Y/N`).

---

## Technical Highlights & Assembly Concepts

| Component / Concept | Implementation Details |
| :--- | :--- |
| **Memory Model** | `.MODEL SMALL` with `.STACK 100H` and `.STARTUP` initialization directive. |
| **Data Structures** | 1D byte arrays (`BURST`, `WAIT`, `TAT`) initialized via `DUP(0)` and traversed using `SI`. |
| **DOS Interrupts** | `INT 21H` functions: `01H` (char input), `02H` (char output), `09H` (string output), and `4CH` (safe exit). |
| **ASCII Arithmetic** | Real-time conversion between ASCII characters and decimal integers (`SUB AL, 30H` / `ADD DL, 30H`). |
| **Modular Procedures** | Decoupled helper routines (`PRINT_TEXT`, `PRINT_CHAR`, `READ_KEY`, `PRINT_NUMBER`) with register preservation (`PUSH`/`POP`). |

---

## Output Preview (Milestone 1 - FCFS)

![Milestone 1 Output](milestone1_output.png)

---

## How to Run

1. Open **EMU8086** (or any 8086-compatible assembler).
2. Load `milestone1_fcfs.asm`.
3. Click **Emulate** $\rightarrow$ **Run** (recommended: set *Step Delay* to `0 ms` for instant execution).
4. Select an algorithm, enter the number of processes (`1-5`), and input the burst time for each process..asm`.
3. Click **Emulate** and then **Run** (set *Step Delay* to `0 ms` for instant output)[cite: 3].
4. Enter the algorithm choice, number of processes (`1-5`), and burst time for each process[cite: 3].
