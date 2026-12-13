# 🖥️ CPU Scheduling Simulator (8086 Assembly)

A complete, interactive console-based **CPU Scheduling Simulator** written in **16-bit 8086 Assembly Language** (compatible with **EMU8086** & **TASM**). This project bridges low-level Computer Architecture concepts with Operating Systems process scheduling algorithms.

---

## 🎯 Project Overview & Features

The simulator models CPU process allocation assuming simultaneous arrival at $t = 0$, supporting up to 5 processes with burst times ranging from `1` to `99`:

- **Dual Scheduling Algorithms:**
  1. **FCFS (First-Come, First-Served):** Executes processes strictly in their arrival order.
  2. **SJF (Shortest Job First - Non-Preemptive):** Sorts processes in ascending order of Burst Time using **Bubble Sort** while dynamically swapping `PID` tags to preserve process identities (`P1`–`P5`).
- **Multi-Digit Numeric I/O:** Custom routines (`READ_NUMBER` & `PRINT_NUMBER`) supporting multi-digit inputs and outputs via stack-based decimal division.
- **Strict Input Validation:** Validates algorithm selection (`1-2`), process count (`1-5`), and burst times (`1-99`) with instant error recovery.
- **Dynamic Column Alignment:** Automatically adjusts spacing for 1-digit and 2-digit values to keep both the results table and the Gantt Chart aligned.
- **Performance Metrics & Visualization:** Computes **Waiting Time**, **Turnaround Time**, their averages (`DIV`), and renders an ASCII **Gantt Chart** timeline.
- **Session Restart Loop:** Allows running multiple simulations consecutively (`Y/N`) with full memory/array reset (`RESET_VARS`).

---

## 📐 Core Scheduling Formulas

For each scheduled process $P_i$:
- **Waiting Time ($WT$):**
  $$WT[i] = WT[i-1] + Burst[i-1] \quad (\text{with } WT[0] = 0)$$
- **Turnaround Time ($TAT$):**
  $$TAT[i] = WT[i] + Burst[i]$$
- **Average Metrics:**
  $$\text{Average } WT = \frac{\sum WT[i]}{N}, \qquad \text{Average } TAT = \frac{\sum TAT[i]}{N}$$

---

## ✅ Completed Milestones

- [x] **Milestone 1:** Core CLI menu, array storage, multi-digit printing (`PRINT_NUMBER`), and **FCFS** scheduling engine.
- [x] **Milestone 2:** **SJF** sorting implementation (`SORT_SJF` with synchronized `PID` swapping), multi-digit input (`READ_NUMBER`), and input validation.
- [x] **Milestone 3:** Average metrics computation (`DIV`), dynamic column alignment (`ALIGN_COL`), ASCII **Gantt Chart** rendering (`DRAW_GANTT`), and program restart loop (`RESET_VARS`).

---

## ⚙️ Technical Architecture

| Module / Procedure | Responsibility |
| :--- | :--- |
| `RESET_VARS` | Clears `BURST`, `WAIT`, `TAT`, and sum accumulators, and restores `PID` (`1..5`) on restart. |
| `READ_NUMBER` | Accumulates multi-digit integers (`TEMP_NUM * 10 + digit`) until `Enter` (`0DH`) is pressed. |
| `SORT_SJF` | Implements nested-loop Bubble Sort on `BURST` while synchronously swapping `PID` entries. |
| `ALIGN_COL` | Dynamically outputs 8 or 9 spaces based on digit count (`>= 10` vs `< 10`) for table alignment. |
| `DRAW_GANTT` | Renders process execution boxes and aligns completion timestamps (`TAT`) beneath timeline bars. |
| `PRINT_NUMBER` | Extracts decimal digits via repeated division by 10 and prints them in order using the Stack (`PUSH`/`POP`). |

---

## 📸 Output Previews

### 1. Final Release — SJF Scheduling & Gantt Chart
![Final SJF Output](final_sjf_output.png)

### 2. Milestone 1 — Initial FCFS Implementation
![Milestone 1 Output](v1_output.png)

---

## ▶️ How to Run

1. Open **EMU8086**.
2. Load `final_cpu_scheduler.asm`.
3. Click **Emulate** $\rightarrow$ **Run** (set *Step Delay* to `0 ms` for instant execution).
4. Choose an algorithm (`1` for FCFS, `2` for SJF), enter the number of processes (`1-5`), input each Burst Time (`1-99`) followed by `Enter`, and press `Y` at the end to test another case.
