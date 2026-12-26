# UART IP Verification with SystemVerilog & UVM

**IP-level design verification | AHB-Lite | UART VIP | UVM RAL | SystemVerilog Assertions | Functional Coverage**

This project implements a reusable UVM verification environment for an AHB-Lite-controlled UART IP. The environment combines independent AHB and UART verification components, a passive interrupt monitor, a register abstraction layer (RAL), and a queue-based scoreboard to check data transfers in both directions. A dedicated SystemVerilog assertion module checks AHB response timing, while a suite of 88 scenario tests exercises UART functionality, register access, error handling and FIFO behavior.

The design under test (DUT), `uart_top`, is treated as a **black box**. All stimulus and checking are performed through its external interfaces; the verification environment does not depend on the DUT's internal RTL hierarchy.

## Verification Summary

| Metric | Result |
| :--- | :--- |
| DUT | Black-box AHB-Lite UART IP |
| Scenario tests | 88 |
| Tests recorded as passed | 88 / 88 (100% test pass rate) |
| Verification feature groups | 8 |
| Checking methods | SVA, UVM scoreboard, RAL, protocol monitoring and functional coverage |

The test status is taken from the supplied `Verification_Plan.xlsx`. A 100% test pass rate is not equivalent to 100% functional, assertion or RTL code coverage; coverage closure must be established from simulator coverage reports.

## Contents

- [Verification scope](#verification-scope)
- [Testbench architecture](#testbench-architecture)
- [Register abstraction layer](#register-abstraction-layer)
- [Scoreboard and data checking](#scoreboard-and-data-checking)
- [Assertion-based verification](#assertion-based-verification)
- [Verification plan and test suite](#verification-plan-and-test-suite)
- [Stimulus and functional coverage](#stimulus-and-functional-coverage)
- [Repository organization](#repository-organization)
- [Running the simulation](#running-the-simulation)

## Verification Scope

| Area | Verification-side implementation |
| :--- | :--- |
| **AHB-Lite** | Active master driver and passive monitor; single, 32-bit word reads/writes, address/data capture, HREADYOUT synchronization and HRESP observation. |
| **UART** | RXD stimulus and concurrent TXD/RXD frame observation, configurable serial timing, start/stop-bit checks and parity checking. |
| **Register access** | Eight modeled 32-bit registers, frontdoor access via RAL, bus-to-register conversion and monitor-based prediction. |
| **Data integrity** | Ordered comparisons between AHB TBR writes and decoded TXD data, and between decoded RXD data and AHB RBR reads. |
| **Interrupt** | Passive observation of the interrupt output and reporting of transitions alongside register status observations. |
| **Assertion-based verification** | Concurrent SVA checks the UART IP’s specified AHB-Lite HREADYOUT response timing directly at the external bus interface. |
| **Coverage** | UART frame configuration coverpoints and cross coverage, with sampling on observed TXD and RXD frames. |
| **Test suite** | 88 scenario tests covering simplex, half-duplex, full-duplex, baud rate, registers, injected errors and FIFO behavior. |

The UART specification supports programmable baud rate, 13×/16× oversampling, character framing and independent transmit/receive FIFO behavior. The verification code exercises the external programming and data interfaces rather than modeling the internal implementation of those features.

## Testbench Architecture

The top-level module instantiates `ahb_if`, `uart_if` and `intr_if`, connects them to the DUT, generates the AHB clock and reset, and passes the virtual interfaces into the UVM hierarchy using `uvm_config_db`. It also instantiates the standalone `ahb_assertion` module using the physical AHB interface, so protocol timing is checked independently of the UVM transaction-level components.

```mermaid
flowchart TB
    TESTS["88 scenario tests<br/>Directed and randomized stimulus"]
    TEST["base_test<br/>Scenario control and shared configuration"]
    AS["AHB read / write sequences"]
    US["UART write sequence"]

    subgraph AHB["AHB agent"]
        direction TB
        ASEQ["ahb_sequencer"]
        ADRV["ahb_driver"]
        AMON["ahb_monitor"]
        ASEQ --> ADRV
    end

    subgraph UART["UART agent"]
        direction TB
        USEQ["uart_sequencer"]
        UDRV["uart_driver"]
        UMON["uart_monitor<br/>TXD + RXD observation"]
        USEQ --> UDRV
    end

    subgraph TOP["Physical testbench"]
        direction LR
        AIF["ahb_if<br/>Address, data and response"]
        DUT["uart_top<br/>BLACK-BOX UART IP"]
        UIF["uart_if<br/>RXD input / TXD output"]
        IIF["intr_if<br/>Interrupt output"]
        AIF <-->|AHB-Lite| DUT
        UIF <-->|Serial data| DUT
        DUT -->|interrupt| IIF
        SVA["ahb_assertion<br/>HREADYOUT timing check"]
        AIF -.->|Clocked bus signals| SVA
    end

    IMON["interrupt_agent<br/>interrupt_monitor"]
    SBD["scoreboard<br/>Data comparison, coverage and logs"]

    TESTS -->|Reuse base test| TEST
    TEST --> AS
    TEST --> US
    AS --> ASEQ
    US --> USEQ
    ADRV --> AIF
    UDRV --> UIF
    AIF -.->|Observe bus transfers| AMON
    UIF -.->|Decode frames| UMON
    IIF -.->|Observe transitions| IMON
    AMON -->|AHB analysis stream| SBD
    UMON -->|TXD and RXD analysis streams| SBD
    IMON -->|Interrupt analysis stream| SBD

    classDef stimulus fill:#E8F1FF,stroke:#4068A8,color:#102D50
    classDef monitor fill:#E1F5EE,stroke:#238570,color:#10483C
    classDef endpoint fill:#EDE9FE,stroke:#7661B8,color:#332263
    classDef checking fill:#FFF1D6,stroke:#B77B21,color:#583900
    classDef blackbox fill:#182738,stroke:#667F97,color:#FFFFFF,stroke-width:3px
    class TESTS,TEST,AS,US,ASEQ,ADRV,USEQ,UDRV stimulus
    class AMON,UMON,IMON monitor
    class AIF,UIF,IIF endpoint
    class SBD,SVA checking
    class DUT blackbox
```

*Figure 1. Original connectivity diagram derived from the component hierarchy, physical interfaces, assertion module, test suite and analysis-port connections in the UVM source. Dashed arrows indicate passive observation; solid arrows represent stimulus or transaction flow.*

### Verification components

| Component | Responsibility |
| :--- | :--- |
| `base_test` | Creates the environment and reusable sequences; provides fixed/random data helper tasks and the overridable `run_scenario()` hook. |
| Scenario tests | Select the UART configuration, execute the required stimulus and check feature-specific behavior using the reusable base test. |
| `ahb_assertion` | Observes clocked AHB interface signals and reports violations of the DUT-specific response timing. |
| `environment` | Builds the agents, scoreboard, RAL model, adapter and predictor, and connects their analysis streams. |
| `ahb_agent` | Drives and observes AHB-Lite register and data transfers with typed transactions. |
| `uart_agent` | Drives UART RXD and independently observes DUT-generated TXD and driven RXD frames. |
| `interrupt_agent` | Passively samples the interrupt output; no sequencer or driver is needed. |
| `configuration` | Shares UART framing parameters and timing calculations with the UART components and scoreboard. |

## Register Abstraction Layer

The RAL model consists of an `ahb_reg_block`, individual `uvm_reg` classes and an `ahb_map` with a four-byte bus width and little-endian addressing.

### RAL transaction and prediction flow

```mermaid
flowchart LR
    REG["ahb_reg_block<br/>Register model + ahb_map"]
    ADP["ahb_adapter<br/>reg2bus()"]
    SEQ["AHB sequencer"]
    DRV["AHB driver"]
    BUS["AHB interface"]
    DUT["uart_top<br/>BLACK BOX"]
    MON["AHB monitor"]
    PRED["uvm_reg_predictor<br/>Uses bus2reg()"]

    REG -->|Frontdoor operation| ADP
    ADP -->|AHB transaction| SEQ
    SEQ --> DRV
    DRV --> BUS
    BUS <--> DUT
    BUS -.-> MON
    MON -->|Observed transfer| PRED
    PRED -->|Update mirrored registers| REG

    classDef ral fill:#EDE9FE,stroke:#7661B8,color:#332263
    classDef buspath fill:#E8F1FF,stroke:#4068A8,color:#102D50
    classDef observed fill:#E1F5EE,stroke:#238570,color:#10483C
    classDef blackbox fill:#182738,stroke:#667F97,color:#FFFFFF,stroke-width:3px
    class REG,ADP,PRED ral
    class SEQ,DRV,BUS buspath
    class MON observed
    class DUT blackbox
```

*Figure 2. Register accesses are translated into AHB transactions, while the predictor derives register updates from monitor-observed bus traffic. The same AHB monitor also publishes transfers to the scoreboard.*

### Register map

| Address | Register | Access in model | Purpose |
| :--- | :--- | :---: | :--- |
| `0x000` | MDR | RW | Selects 13× or 16× oversampling. |
| `0x004` | DLL | RW | Low byte of the baud divisor. |
| `0x008` | DLH | RW | High byte of the baud divisor. |
| `0x00C` | LCR | RW | Word length, stop bits, parity and baud generator control. |
| `0x010` | IER | RW | FIFO and parity-related interrupt enables. |
| `0x014` | FSR | RO / W1C fields | FIFO status and write-one-to-clear parity error status. |
| `0x018` | TBR | WO | Transmit data buffer. |
| `0x01C` | RBR | RO | Receive data buffer. |

The individual register classes describe field widths, least-significant bit positions, reset values and access policies. The adapter bridges `uvm_reg_bus_op` and `ahb_transaction`; the predictor consumes observed bus operations rather than accessing internal DUT signals.

## Scoreboard and Data Checking

The scoreboard reconstructs end-to-end data integrity using two independent ordered comparison paths. Transactions can arrive from the bus and UART monitors at different simulation times, so each stream is buffered until its matching stream is available.

```mermaid
flowchart LR
    AHB["AHB monitor<br/>write_ahb()"]
    TX["TXD observed frame<br/>write_uart_txd()"]
    RX["RXD observed frame<br/>write_uart_rxd()"]
    IRQ["Interrupt monitor<br/>write_intr()"]

    subgraph TXPATH["Transmit: AHB to UART"]
        direction LR
        TBRQ["ahb_tbr_q"]
        TXQ["uart_txd_q"]
        TXCMP["compare_ahb_to_uart_txd()"]
        TBRQ --> TXCMP
        TXQ --> TXCMP
    end

    subgraph RXPATH["Receive: UART to AHB"]
        direction LR
        RXQ["uart_rxd_q"]
        RBRQ["ahb_rbr_q"]
        RXCMP["compare_uart_rxd_to_ahb()"]
        RXQ --> RXCMP
        RBRQ --> RXCMP
    end

    AHB -->|TBR write 0x018| TBRQ
    AHB -->|RBR read 0x01C| RBRQ
    TX --> TXQ
    RX --> RXQ
    TXCMP -->|Configured data width| RESULT["MATCH / MISMATCH<br/>UVM reporting"]
    RXCMP -->|Configured data width| RESULT
    AHB -->|IER / FSR read| LOG["Status and interrupt logs"]
    IRQ --> LOG
    TX --> COV["uart_frame_cg<br/>Functional coverage"]
    RX --> COV

    classDef source fill:#E1F5EE,stroke:#238570,color:#10483C
    classDef queue fill:#E8F1FF,stroke:#4068A8,color:#102D50
    classDef check fill:#FFF1D6,stroke:#B77B21,color:#583900
    class AHB,TX,RX,IRQ source
    class TBRQ,TXQ,RXQ,RBRQ queue
    class TXCMP,RXCMP,RESULT,LOG,COV check
```

*Figure 3. Original scoreboard dataflow based on the four analysis implementations and the transaction queues in `scoreboard.sv`.*

The scoreboard clones incoming transactions before buffering them, then removes one item from each matching pair of queues. Its comparison helper uses the configured word length to compare only the relevant 5, 6, 7 or 8 data bits.

- **TX path:** an AHB write to TBR is matched with a decoded UART TXD frame.
- **RX path:** a decoded UART RXD frame is matched with an AHB read from RBR.
- **Status observation:** IER and FSR reads and interrupt transitions are reported by the scoreboard separately from payload comparisons.

## Assertion-Based Verification

The `ahb_assertion.sv` module performs signal-level checking on the AHB interface. Unlike the scoreboard, which compares completed transactions, concurrent assertions evaluate clock-by-clock behavior without depending on the agent's analysis streams or the DUT's internal RTL.

### Integration

The assertion module is instantiated in the top-level testbench:

```systemverilog
ahb_assertion ahb_sva(ahb_vif);
```

It is a static SystemVerilog module, not a UVM component, so UVM factory registration and virtual-interface configuration are not required for this instance.

### HREADYOUT response timing

| Assertion element | Implementation |
| :--- | :--- |
| Sequence | `hreadyout_sequence` |
| Property | `hreadyout_check` |
| Assertion label | `hreadyout_assert` |
| Sampling event | Positive edge of `HCLK` |
| Reset condition | Disabled while `HRESETn` is low |
| Trigger | Selected transfer, `HREADYOUT = 1`, `HTRANS = NONSEQ (2'b10)` or `SEQ (2'b11)`, and a mapped register address |
| Expected response | `HREADYOUT = 0` for the next two sampled cycles, followed by `HREADYOUT = 1` |
| Failure reporting | `uvm_error` with the assertion module's report ID |

```mermaid
flowchart LR
    A["Clock N<br/>Valid address accepted<br/>HREADYOUT = 1"]
    B["Clock N+1<br/>HREADYOUT = 0"]
    C["Clock N+2<br/>HREADYOUT = 0"]
    D["Clock N+3<br/>HREADYOUT = 1"]
    A --> B --> C --> D
    classDef request fill:#E8F1FF,stroke:#4068A8,color:#102D50
    classDef waitstate fill:#FFF1D6,stroke:#B77B21,color:#583900
    classDef complete fill:#E1F5EE,stroke:#238570,color:#10483C
    class A request
    class B,C waitstate
    class D complete
```

*Figure 4. Expected sampled HREADYOUT sequence following an accepted address phase, derived from the implemented SVA and the UART IP timing waveform.*

The property uses non-overlapped implication (`|=>`) and clock-cycle delays (`##1`). It applies to both reads and writes across the eight mapped word addresses from `0x000` through `0x01C`.

**Protocol scope:** The two-wait-state requirement is specific to this UART DUT's expected timing, not a universal AHB-Lite protocol requirement. The property checks HREADYOUT timing; it does not by itself prove data correctness, address stability, response legality or complete AHB-Lite compliance.

### AHB assertion coverage

Complementary `cover property` checks can track accepted AHB read and write transfers using `HWRITE`, `HSEL`, `HTRANS`, `HREADYOUT` and the mapped address set. These checks belong alongside the concurrent assertions in the AHB assertion module, rather than inside the scoreboard's UART covergroup. A read/write cover property records an accepted address phase; the HREADYOUT assertion checks the subsequent response timing.

## Verification Plan and Test Suite

The `testcase/` directory contains 88 scenario tests. The verification plan defines the feature, configuration, stimulus, expected pass condition, checking method, test name and recorded status for each test.

### Test suite breakdown

| Feature group | Tests | Recorded pass | Verification focus |
| :--- | ---: | ---: | :--- |
| Simplex TX | 16 | 16 | AHB TBR writes to UART TXD; start bit, 5–8 data bits, parity and stop bits. |
| Simplex RX | 16 | 16 | UART RXD to AHB RBR reads; start bit, 5–8 data bits, parity and stop bits. |
| Half-duplex | 16 | 16 | Sequential RX and TX operations with independent payload checking. |
| Full-duplex | 16 | 16 | Concurrent RX and TX operations with independent payload checking. |
| Baud rate | 12 | 12 | Five fixed rates and a randomized rate for each of 13× and 16× oversampling. |
| Registers | 4 | 4 | Reset values, read/write access, FIFO status and write-one-to-clear behavior. |
| Errors | 4 | 4 | Injected start-bit, odd/even parity and stop-bit errors. |
| FIFO | 4 | 4 | TX and RX FIFO traffic levels and status flags. |
| **Total** | **88** | **88** | **All cases marked Pass in the supplied verification plan.** |

### Representative test classes

| Feature group | Test class |
| :--- | :--- |
| Simplex TX | `simplex_tx_start_bit_test` |
| Simplex RX | `simplex_rx_start_bit_test` |
| Half-duplex | `half_duplex_start_bit_test` |
| Full-duplex | `full_duplex_start_bit_test` |
| Baud rate | `baudrate_4800_osm_13_test` |
| Registers | `value_after_reset_test` |
| Errors | `start_bit_error_test` |
| FIFO | `basic_tx_fifo_test` |

The first four groups each cover 16 framing scenarios: one start-bit case, four data-length cases, four odd-parity cases, four even-parity cases, one no-parity case and two stop-bit cases. Baud-rate testing covers 4,800, 9,600, 19,200, 57,600 and 115,200 baud plus randomized rates, under both oversampling modes.

The full test inventory and individual expected outcomes are documented in `Verification_Plan.xlsx`. Place the workbook alongside this README when publishing the verification plan.

## Stimulus and Functional Coverage

### UART configuration

The same configuration object controls frame generation and observation, providing a common interpretation of the programmed UART settings.

| Parameter | Configurable values |
| :--- | :--- |
| Data length | 5, 6, 7 or 8 bits |
| Parity | None, odd or even |
| Stop bits | 1 or 2 |
| Oversampling | 13× or 16× |
| Desired baud rates (baud) | 2,400; 4,800; 9,600; 19,200; 38,400; 57,600; 76,800; 115,200 |
| UART input clock settings (MHz) | 50, 100, 150, 200, 250, 300, 350, 400 |

The configuration computes the programmed divisor from the requested baud rate and selected oversampling factor, and computes the nominal bit duration used by the UART VIP.

### Reusable stimulus

The following helper tasks are provided by `base_test`:

| Task | Purpose |
| :--- | :--- |
| `ahb_write_fixed_data(addr, data)` | Write a specified 32-bit value to a register address. |
| `ahb_write_random_data(addr)` | Write randomized data to a fixed address. |
| `ahb_read_data(addr)` | Read from a specified AHB address. |
| `uart_write_fixed_data(data, error_type)` | Request UART transmission of a specified payload. |
| `uart_write_random_data(error_type)` | Request UART transmission with randomized payload data. |

The UART transaction defines normal, start-bit, parity-bit and stop-bit error modes. The driver contains corresponding frame-generation branches (shortened start bit, inverted parity and low stop bit). Fault-oriented tests must set the error type on the actual UART transaction sent to the driver.

### Coverage strategy

| Coverage target | Observation or check |
| :--- | :--- |
| Word length, parity and stop-bit configuration | Frame coverpoints and their cross in `uart_frame_cg`. |
| Baud-rate and oversampling settings | Configurable stimulus targets; inspect simulator coverage for the corresponding bins and cross. |
| AHB response timing | `hreadyout_assert` checks the DUT-specific two-wait-state sequence. |
| AHB read/write occurrence | Complementary concurrent cover properties can track accepted mapped read/write transfers. |
| AHB-to-UART data transfer | Scoreboard TX comparison path. |
| UART-to-AHB data transfer | Scoreboard RX comparison path. |
| Start, parity and stop behavior | UART monitor frame checks and negative-test stimulus. |
| Register status and interrupt | Observed register values and interrupt transition reports. |

Functional coverage is sampled when TXD or RXD frames are published to the scoreboard. In `report_phase()`, the base test examines UVM error and fatal counts and reports `TEST_PASSED` or a failure.

The supplied verification plan records 88 passed cases. Functional-coverage percentages, assertion coverage, assertion attempt counts, regression seed counts and RTL code coverage are not established by the plan; use simulator reports to quantify those results. Because the DUT is a black box, internal RTL coverage is not assumed to be available.

## Repository Organization

The following is a suggested organization for the supplied verification-side source files. Adjust directory names to the checked-out repository; the `register/` location follows the relative includes in `regmodel_pkg.sv`.

```text
.
├── README.md
├── Verification_Plan.xlsx
├── config/
│   ├── config_pkg.sv
│   └── configuration.sv
├── vip/
│   ├── ahb_vip/
│   │   ├── ahb_if.sv
│   │   ├── ahb_assertion.sv
│   │   ├── ahb_pkg.sv
│   │   ├── ahb_transaction.sv
│   │   ├── ahb_sequencer.sv
│   │   ├── ahb_driver.sv
│   │   ├── ahb_monitor.sv
│   │   └── ahb_agent.sv
│   ├── uart_vip/
│   │   ├── uart_if.sv
│   │   ├── uart_pkg.sv
│   │   ├── uart_transaction.sv
│   │   ├── uart_sequencer.sv
│   │   ├── uart_driver.sv
│   │   ├── uart_monitor.sv
│   │   └── uart_agent.sv
│   └── interrupt_vip/
│       ├── intr_if.sv
│       ├── intr_pkg.sv
│       ├── interrupt_transaction.sv
│       ├── interrupt_monitor.sv
│       └── interrupt_agent.sv
├── regmodel/
│   ├── regmodel_pkg.sv
│   ├── ahb_reg_block.sv
│   ├── ahb_adapter.sv
│   └── register/
│       ├── MDR_reg.sv
│       ├── DLL_reg.sv
│       ├── DLH_reg.sv
│       ├── LCR_reg.sv
│       ├── IER_reg.sv
│       ├── FSR_reg.sv
│       ├── TBR_reg.sv
│       └── RBR_reg.sv
├── sequences/
│   ├── seq_pkg.sv
│   ├── ahb_write_sequence.sv
│   ├── ahb_read_sequence.sv
│   └── uart_write_sequence.sv
├── tb/
│   ├── env_pkg.sv
│   ├── environment.sv
│   ├── scoreboard.sv
│   └── testbench.sv
└── testcase/
    ├── test_pkg.sv
    ├── base_test.sv
    ├── simplex_tx_start_bit_test.sv
    ├── simplex_rx_start_bit_test.sv
    ├── half_duplex_start_bit_test.sv
    ├── full_duplex_start_bit_test.sv
    └── ... (remaining scenario test sources; 88 tests in total)
```

## Running the Simulation

### Prerequisites

- A SystemVerilog simulator with a compatible UVM library.
- An authorized simulation model of `uart_top` with matching external ports.
- The test package referenced by the top-level testbench, containing the base test and the registered scenario tests.
- A simulator file list and include directories for the package sources and register subdirectory.

### Compilation dependencies

Compile the interface definitions before classes that declare their virtual interfaces. Load the UVM library and macro definitions, then compile the project packages in dependency order:

```text
UVM library + macros
    ↓
ahb_if.sv / uart_if.sv / intr_if.sv
    ↓
config_pkg.sv
    ↓
ahb_pkg.sv / uart_pkg.sv / intr_pkg.sv
    ↓
regmodel_pkg.sv / seq_pkg.sv
    ↓
env_pkg.sv
    ↓
test_pkg.sv (base test + all scenario classes)
    ↓
ahb_assertion.sv (standalone module; AHB interface already compiled)
    ↓
testbench.sv + authorized UART DUT model
```

Class definitions included by a package should not be compiled again as standalone class files. Compile the assertion module as a standalone design unit, with UVM macros and the UVM reporting package available for its failure action. Configure the simulator with the appropriate include directories.

For example, after preparing a VCS file list and selecting an actual factory-registered scenario class, the typical command structure is:

```bash
vcs -full64 -sverilog -ntb_opts uvm-1.2 -f files.f -top testbench -o simv
./simv +UVM_TESTNAME=simplex_tx_start_bit_test +UVM_VERBOSITY=UVM_LOW
```

The commands are illustrative; adapt the file list, simulator/UVM setup and test name to your local repository. The base test's `run_scenario()` is an extension point rather than a complete standalone scenario. For a full regression, select all 88 factory-registered test names from the verification plan, run each scenario and collect the UVM summary and simulator coverage reports.

## Reference and Attribution

This repository presents the final project completed by Tran Hoang An Ngo as part of the Design Verification course at ICTC. All diagrams in this README were created by Chat GPT support based on the SystemVerilog/UVM implementation to illustrate the testbench architecture and transaction flows.
> The DUT is treated as a black box; only material that is authorized for public distribution should be included in the repository.
