# MemoryArbitrator features

## F-001

requirement_ids: R-dv-029-001

module: MemoryArbitrator

definition: i_nRst is synchronous active-low; only source rising edges clear active state, beat count, busy flag, bank/index, write stencil, etc. Colors, addresses, read caches, and masks that are not reset must be established by legal transactions before use. fifoFull/fifoComplete are undriven and constantly Z in functional simulation; they do not indicate the existence of a command FIFO.

interface: gpuClk, i_nRst, fifoFull, fifoComplete, req_o, cnt_o, adr_o, dat_o, sel_o, wrt_o, saveLoadOnGoing, importedBGBlock

timing: Bus outputs are combinational functions of the current state/inputs and may be sampled before the edge after inputs have been stable for 1ns; sequential state updates on the gpuClk edge.

boundary: Fix all parameters to their defaults only; memory commands, TEX, CLUT, and background transactions are all in scope. Addresses/data have transaction meaning only within the corresponding req/write/completion windows.

## F-002

requirement_ids: R-dv-029-002

module: MemoryArbitrator

definition: When idle, initiate a request only when ack_i=0, prioritizing memoryWriteCommand[2:0] != 0, then a saveBGBlock transition from 0 to nonzero with a value of 2/3 or 1 with blending, then CLUT, and finally TEX. On the first beat, req=1; the command address is command21:7 shifted left by 5, the CLUT address is shifted left by 5, and TEX selects the L address, otherwise R, shifted left by 3; the first background beat address is 0. On the first beat, wrt_o=0; cnt for command 1 is 0, for commands 2/3/4 and BG/CLUT it is 7, and for TEX it is 1. A zero low-three-bit code does not request a memory command, even when upper command fields are nonzero. Codes 5, 6 and 7 issue the idle request at the command block address with cnt_o=0 and wrt_o=0, and each accepting rising edge sets busy and latches address/colors, but leaves the controller idle. Holding such a code repeats this request whenever ack_i=0; ack_i=1 suppresses it. Clearing the code resumes ordinary arbitration but does not clear busy. Busy remains set until reset or the final termination edge of a subsequent active transaction.

interface: gpuClk, i_nRst, memoryWriteCommand, ack_i, saveBGBlock, isBlending, requClutCacheUpdate, requTexCacheUpdateL, requTexCacheUpdateR, adr_o, cnt_o, req_o, wrt_o

timing: Request selection is the combinational value before the edge; for commands 1/2/3/4, BG, CLUT and TEX the rising edge latches an active transaction, whose subsequent cnt defaults to 0; codes 5/6/7 remain idle as described above.

boundary: No request is issued while idle with ack high; simultaneous L/R addresses select L, but the completion side is latched separately according to the R request; holding a nonzero command initiates it again during a later idle period.

## F-003

requirement_ids: R-dv-029-003

module: MemoryArbitrator

definition: After entering the active state, req remains 1 while ack_i=1; ack_i=0 makes req low in that cycle and schedules idle or the subsequent BG phase on the next edge. Low ack ends the transaction rather than waiting indefinitely. For fill, command read/writeback, CLUT, and background operations, each active edge with ack_i=1 advances the beat index and the active byte offset is (beat modulo 8) times 4. TEX also advances on each such edge, but its byte offset is (beat modulo 2) times 4. Pixel-pair writes keep the latched pair index and address unchanged throughout all active ack-high edges. None of these operations stops automatically at the advertised length.

interface: gpuClk, ack_i, req_o, cnt_o, adr_o, wrt_o, memoryWriteCommand

timing: Stabilize ack during the low phase first; check the current beat address before the edge and the advanced outputs after the edge; cnt has length meaning only on the first beat.

boundary: ack going low early at any beat, standard 1/2/8 beats, and wraparound beyond 8 beats; do not count external timeouts as error detection.

## F-004

requirement_ids: R-dv-029-004

module: MemoryArbitrator

definition: A command with low 3 bits equal to 1 is a pixel-pair write: field 55:40 is the low 16-bit color, 39:24 is the high 16-bit color, 23:22 gives the validity of the two halfwords, and 6:4 is the pair index; the active write address is the latched block address plus pair×4, and data is {high color,low color}. The latched pair and this active address remain fixed even if ack stays high for multiple edges. Command 2 fills 8 words, replicating color 55:40 into both halfwords, with the mask fully valid and the active address advancing by (beat modulo 8)×4. Each halfword mask expands into two sel bits.

interface: memoryWriteCommand, gpuClk, ack_i, adr_o, dat_o, sel_o, wrt_o, req_o

timing: Colors and masks are latched on the initiation edge; while active with ack high, wrt=1; the first beat still uses the default read-direction value.

boundary: Colors all 0/all 1/distinct, masks 00/01/10/11, pair 0/7, first and last blocks; changes to command inputs during activity do not replace the latched colors.

## F-005

requirement_ids: R-dv-029-005

module: MemoryArbitrator

definition: At initiation, TEX selects the current L address if the L request is high, otherwise the current R address; the completion side separately latches the R request bit. During active ack-high cycles, the address is still selected from the current request/address inputs by this same L-first rule, shifted left by 3 and offset by (beat modulo 2) times 4. It alternates offsets 0 and 4 when those inputs remain stable, including runs longer than two beats. Whenever the low three beat-index bits are zero (beats 0, 8, 16, and so on), the active ack-high edge captures dat_i as the low 32 bits and neither completion side is asserted. On the other active ack-high beats, the latched completion side is asserted. TexCacheWrite is asserted in the termination cycle when ack goes low; TexCacheData combines the current dat_i as its high half with the most recently captured low half. adrTexCacheWrite remains the initiating byte address shifted right by 3, independent of later request/address changes.

interface: requTexCacheUpdateL, requTexCacheUpdateR, adrTexCacheUpdateL, adrTexCacheUpdateR, gpuClk, ack_i, dat_i, TexCacheData, TexCacheWrite, adrTexCacheWrite, updateTexCacheCompleteL, updateTexCacheCompleteR

timing: The completion side and TexCacheWrite occupy different windows; the high data half follows dat_i directly; sample 1ns into the termination cycle.

boundary: L only, R only, both requests, different addresses/data, early low ack; check the 64-bit value only in the valid writeback window.

## F-006

requirement_ids: R-dv-029-006

module: MemoryArbitrator

definition: The CLUT first beat has cnt7; the active address uses the current adrClutCacheUpdate and the low 3 beat bits×4. When ack is high, an internal cache write intent is issued; ClutCacheWrite and ClutWriteIndex are registered on the source edge, while ClutCacheData always passes dat_i through directly; at beat7, the completion output is 1.

interface: requClutCacheUpdate, adrClutCacheUpdate, gpuClk, ack_i, dat_i, ClutCacheWrite, ClutWriteIndex, ClutCacheData, updateClutCacheComplete

timing: Check pre-edge address/completion separately from post-edge write flag/index; the data itself has no corresponding register.

boundary: beat0/7, 8 consecutive beats and early termination, address changes during activity; ClutCacheData must not be treated as data delayed by one beat.

## F-007

requirement_ids: R-dv-029-007

module: MemoryArbitrator

definition: Only a saveBGBlock transition from 0 to nonzero triggers an operation. 1 reads the background only with blending; 2/3 first write 8 words, taking data and masks directly from the corresponding beat of the current exported block. Write termination generates resetMask; with blending and a value other than 3, issue another read first beat and read loadAdr; otherwise, terminate and generate a pipeline reset pulse. Read termination issues an import pulse and pipeline reset; the imported block is arranged as 8 32-bit dat_i values.

interface: saveBGBlock, isBlending, saveAdr, loadAdr, exportedBGBlock, exportedMSKBGBlock, gpuClk, ack_i, adr_o, dat_o, sel_o, wrt_o, resetMask, resetPipelinePixelStateSpike, importBGBlockSingleClock, importedBGBlock, saveLoadOnGoing

timing: The first beat sets busy, and the final termination edge clears busy; the background cache is valid only after a legal read history, and the source keeps save/load/export stable until completion.

boundary: saveBlock 0/1/2/3×blending, no retrigger while held, retrigger after 0, read after write, no further read for flush3.

## F-008

requirement_ids: R-dv-029-008

module: MemoryArbitrator

definition: Command 3 reads 8 words into one of two banks, each containing 8 32-bit words; the bank is command3. The corresponding 16-bit pixel mask comes from 55:40; when command22 is 1, clear the other bank's mask. The cache and masks are not fully reset; both banks must first be legally loaded separately before use.

interface: memoryWriteCommand, gpuClk, ack_i, dat_i, adr_o, req_o, saveLoadOnGoing

timing: The read-bank cache is written through a pipeline of active beats and their indices; use the writeback command only after termination.

boundary: bank0/1, masks all zeros/all ones/alternating, clearing the other bank versus retaining it; do not check data in an uninitialized bank.

## F-009

requirement_ids: R-dv-029-009

module: MemoryArbitrator

definition: Command 4 writes back 8 words. bank=command3, VVIndex=27:24; the pixel source starting point rotates forward by bank×16+VVIndex 16-bit pixels modulo 32, then advances by 2 pixels per beat; the two halfwords come from this cyclic pixel sequence. command4 forces the most significant bit of each halfword to 1. When command5 is 1, only pixels whose corresponding stencil bit is 0 are written, and the source pixel mask must still be valid. stencil comes from 55:40, with two bits selected according to the current beat. After termination, command23:22 selects clearing the bank0/1 mask.

interface: memoryWriteCommand, gpuClk, ack_i, dat_o, sel_o, adr_o, wrt_o

timing: bank, rotation, stencil, force/check, and bank-clear controls are latched on the first beat; observe each active beat with ack high.

boundary: VVIndex0..15, including odd-halfword rotations, the cross-bank modulo-32 boundary, all four stencil pairs, force/check combinations, and another writeback after clearing a bank.
