## F-001

requirement_ids: ["R-MIPS-25B-001"]

module: Controller

definition: The complete Controller retains the five-stage pipeline, ROM, and RAM containing 64 32-bit words. It advances on rising edges of Clk, and Reset is active high. Peripheral result_valid/result_data are asynchronously cleared on a rising edge of Reset; CPU pipeline/PC reset must be held for at least 8 Clk cycles. Inputs must be stable before reset release, driving occurs after falling edges, and results are observed after propagation has settled following rising edges. Reset does not reload ROM/RAM; do not assess capabilities using a history with no reset.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.

## F-002

requirement_ids: ["R-MIPS-25B-002"]

module: Controller

definition: PROGRAM_FILE is fixed to "code.txt". The public attachment contains 32-bit hexadecimal instruction words. ROM is read using byte PC>>2, has a capacity of 1025 words, and unwritten locations are filled with NOP. test_data.txt contains the RAM power-up initial words; uncovered words are 0. The fixed firmware consists, in order, of 8 NOPs, then ADDI r8,r0,-8; thereafter, each non-NOP is followed by 8 NOPs, with the non-NOPs in this order: LW r9,0(r8), ADDI r10,r9,7, SW r10,0(r0), LW r11,0(r0), ADDI r11,r11,-3, SW r11,4(r8). All remaining locations within the ROM are NOPs. The byte program counter is 32 bits and continues advancing between executions of the fixed firmware. The original complete CPU is retained; ISA correctness for other programs or branches is not guaranteed.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.

## F-003

requirement_ids: ["R-MIPS-25B-003"]

module: Controller

definition: Byte address fffffff8 is the 32-bit input peripheral, and fffffffc is the state-holding output peripheral. Peripheral reads select using the full address, without aliasing based on low bits; writes to the input are ignored, and peripheral writes do not reach RAM. The output accepts only SW width (BHW=2); SB/SH cannot produce output. This fixed program uses only word accesses. Count rising edges after reset release starting at 1. For each integer k >= 0, the input read is latched on edge 21 + k*1073741824; a new reset restarts this count. Thus, input_data may change during other cycles as long as it is stable at that sampling edge; legal tests must not depend on unreached software branches.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.

## F-004

requirement_ids: ["R-MIPS-25B-004"]

module: Controller

definition: The fixed program adds 7 to the sampled input using 32-bit modular arithmetic, writes it to RAM byte address 0, reads it back, and then adds the sign-extended immediate -3. The final value is the sampled input+4. r0 reads as zero, and NOP does not change functional registers. Addition does not trigger an overflow exception. RAM word accesses preserve all 32 bits, and the negative immediate must be sign-extended, not treated as 65533; this is the complete observable arithmetic contract for the fixed legal software domain.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.

## F-005

requirement_ids: ["R-MIPS-25B-005"]

module: Controller

definition: For each integer k >= 0, edge 66 + k*1073741824 after reset release produces one cycle with result_valid=1, and result_data updates to the input sampled on edge 21 + k*1073741824 plus 4 modulo 2^32. On the following edge valid returns to 0; it is 0 on all other edges. Data is retained between result writes until reset. The 32-bit byte program counter advances by 4 and wraps, so the unchanged fixed firmware repeats after 1073741824 rising edges; it does not halt after its first result. Reset takes priority over output, so even if asserted just before the scheduled output, no old transaction leaks through.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.

## F-006

requirement_ids: ["R-MIPS-25B-006"]

module: Controller

definition: Use only deterministic binary inputs and the fixed PROGRAM_FILE; hierarchical probes, backdoors, force, and ROM replacement are prohibited. Data comparison points include inter-edge reset windows, after settling following every rising edge, and after input changes between edges. Reference expectations depend only on input history and the public firmware. Pipeline BHW propagation and the writeback-address race have been fixed in this version; the old top level without outputs and the original branch path are not measurement targets for the new problem.

interface: ["Clk", "Reset", "input_data", "result_valid", "result_data"]

timing: Observe according to the source clock/derived clock or inter-edge reset window explicitly specified in this item; sample values after output propagation has settled.

boundary: Only fixed parameters, firmware, and reachable native input histories are public; do not extrapolate to undisclosed ports or undefined X/Z domains.
