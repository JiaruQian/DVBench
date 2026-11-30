# sf_camera_reader testplan

## T1

feature_ids: F1

requirement_ids: R-dv-027-001

stimulus: First set rst=1, i_camera_reset=0, and i_clk_locked=0 and run both clocks for 20 cycles; after release, run for 50 cycles. Separately pulse only rst, drive only i_camera_reset low, and drive only i_clk_locked low, including resets during operation.

expected: Pixel capture and counting operate on rising edges of i_pix_clk; FIFO reading and status synchronization operate on rising edges of clk. !i_camera_reset or !i_clk_locked clears capture, byte assembly, and pixel/row counts on a pixel rising edge. rst or !i_clk_locked synchronously resets the FIFO and cross-domain state, but rst does not directly reset pixel assembly/counting; resetting only the camera does not clear the FIFO either. After reset is deasserted on the FIFO write and read sides, each side must undergo 5 edges of its own clock domain before its internal reset wait ends. There is no asynchronous camera reset.

checker: Reset the corresponding domains separately according to the independent input histories of the two clocks, and compare valid outputs and four-state values 0.1ns after each edge; do not indiscriminately clear the other domain's model because of a particular reset.

implementation_id: V1

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T2

feature_ids: F2

requirement_ids: R-dv-027-002

stimulus: Combine enable/memory_ready/vsync, attempt starts both when a bank is available and when both banks are occupied, and drain sequentially after frame completion, including enable pauses and cancellation by low memory_ready.

expected: When i_enable=1, capture is inactive, i_vsync=0, an empty bank has been allocated, and i_memory_ready=1, capture starts on the next pixel edge. i_vsync=0 and memory_ready=0 cancel capture; low i_enable only prevents starting and pixel reception and does not directly clear capture that has already started. High i_vsync sets busy to 1, regardless of enable; when vsync is low, busy is high, the FIFO is empty, and capture is still active, busy is cleared and a completion event is generated. The completion event becomes an o_captured pulse through a pixel-domain toggle and an XOR of a three-cycle shift in the clk domain. o_inactive is the clk-domain synchronized value of the FIFO all-empty state, updated after confirmation by two consecutive high/low history bits.

checker: Maintain capture state, bank occupancy, and the completion toggle from the input history, and independently predict busy/captured/inactive according to each domain's actual valid windows; check both event and no-event cases.

implementation_id: V2

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T3

feature_ids: F3

requirement_ids: R-dv-027-003

stimulus: Drive lines of lengths 1, 2, 3, 4, 5, 7, and 8, with multiple sets of seed data; alternate consecutive short lines with fewer than four bytes, trailing residual bytes after complete words, and enable pause and resume. With native clocks and BUFFER_SIZE=12, sustain exactly 2^24 complete words in one allocated bank, drain the two-stage write pipeline with hsync low, then resume four bytes in the same bank and release. Use debug mode to observe the repeated zero-count pattern; separately publish counts 2^24-1 from both banks.

expected: Bytes are received only on pixel edges when capture has started, enable is high, a bank has been allocated, and hsync/vsync are both high. Four bytes are assembled into a 32-bit word with the first arrival in the high bits; when a group is complete, a two-stage pixel-cycle write is scheduled. If fewer than four bytes have been assembled and there is not yet a complete word, low hsync does not release the bank or clear the residual bytes, and assembly continues on the next line; if the bank's current 24-bit complete-word count is nonzero and capture and enable remain active, the bank is released and trailing bytes totaling fewer than four are discarded only when the hsync/vsync condition is not met and both stages of the write pipeline are empty. A new bank starts at byte position 0. The complete-word count wraps modulo 2^24. If it is zero after a wrap, a low hsync/vsync condition does not release the bank or discard residual bytes merely because words were received earlier. Reception can resume in that same bank; after another complete word makes the count nonzero, the usual release rule applies.

checker: An independent byte queue accepts only legal pixels and forms expected words according to the actual cross-line and release rules; compare word by word within valid FIFO read windows, and do not use an oracle that independently zero-pads each line. Use the independent modulo-2^24 history count: at zero wrap check bank retention/no publication; after one additional word check normal release and published size one, with zero-count debug pattern in the read word.

implementation_id: V3

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T4

feature_ids: F4

requirement_ids: R-dv-027-004

stimulus: Alternate debug on and off and prepare with an odd/even number of pixel cycles with low vsync and low memory_ready, then send at least two complete words, repeating across banks. With native clocks and BUFFER_SIZE=12, sustain exactly 2^24 complete words in one allocated bank, drain the two-stage write pipeline with hsync low, then resume four bytes in the same bank and release. Use debug mode to observe the repeated zero-count pattern; separately publish counts 2^24-1 from both banks.

expected: When debug is off, assembled pixels are output. When debug is on, a word whose pre-edge 24-bit complete-word count is zero in phase 1 is 001F001F and words with nonzero count are 07D007D0; in phase 0, a zero-count word is FFFFFFFF and nonzero-count words are F800F800. The phase toggles each time capture starts; when vsync is low and memory_ready is low, the phase toggles on every pixel edge. The phase is initially cleared to 0 by camera reset; the pattern's first word is determined by this bank's complete-word count being 0. The zero-count pattern repeats after a modulo-2^24 count wrap within the same bank.

checker: Count phase toggles and word indices within each bank only from input history, independently select constants, and compare valid FIFO data. Use the independent modulo-2^24 history count: at zero wrap check bank retention/no publication; after one additional word check normal release and published size one, with zero-count debug pattern in the read word.

implementation_id: V4

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T5

feature_ids: F5

requirement_ids: R-dv-027-005

stimulus: Send long lines of 4095, 4096, 4097, and 4101 words, fill both banks without reading, and then attempt a third line; resume input after releasing one bank. With native clocks and BUFFER_SIZE=12, sustain exactly 2^24 complete words in one allocated bank, drain the two-stage write pipeline with hsync low, then resume four bytes in the same bank and release. Use debug mode to observe the repeated zero-count pattern; separately publish counts 2^24-1 from both banks.

expected: Fixed BUFFER_SIZE=12, with physically 4096 32-bit words per bank and two banks. Allocation of an empty bank gives priority to bank0. When both banks are occupied, no writable bank is available and pixels are ignored, but the pixel counter continues counting according to hsync. The capture unit does not truncate or split lines at 4096 words; for a sustained long line, the write address wraps modulo 4096, the 24-bit word count continues incrementing modulo 2^24, and, when a bank is released with a nonzero count, the published size is that count. A zero wrapped count retains the active bank as specified in R-dv-027-003; physical data remaining in RAM does not by itself trigger publication. The read address also wraps at 12 bits. Do not treat 4096 as an automatic backpressure boundary.

checker: Use independent finite-capacity bank storage and a wide-count model to handle overwrites/wraparound; check size, bank availability, and valid data point by point, and do not assume lossless operation beyond capacity. Use the independent modulo-2^24 history count: at zero wrap check bank retention/no publication; after one additional word check normal release and published size one, with zero-count debug pattern in the read word.

implementation_id: V5

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T6

feature_ids: F6

requirement_ids: R-dv-027-006

stimulus: Vary the phases and rates of the two clocks so that the two banks publish sequentially or nearly simultaneously; delay read activate, alternately read and release banks, and continue writing. With native clocks and BUFFER_SIZE=12, sustain exactly 2^24 complete words in one allocated bank, drain the two-stage write pipeline with hsync low, then resume four bytes in the same bank and release. Use debug mode to observe the repeated zero-count pattern; separately publish counts 2^24-1 from both banks.

expected: After the capture unit releases a bank with a nonzero current 24-bit word count, it publishes its word count; publication and read completion each cross domains using a three-cycle shift and confirmation from consecutive high/low history. After the read side receives a publication, it records size, selects a bank in advance, and waits for RAM prefetch before asserting ready. When both banks are readable, selection alternates according to the next-bank preference; ambiguity when both first arrive simultaneously is resolved by a synchronized selection value that is 1 when only bank1 is published on the write side and 0 otherwise. After read activate is deasserted, the consumed bank becomes writable again through completion acknowledgment and cannot be reused before the handshake returns.

checker: Predict ready, size, and selection using independent bank ownership/publication/release histories and synchronization acknowledgment queues; reading DUT internal bank state as expected is prohibited. Use the independent modulo-2^24 history count: at zero wrap check bank retention/no publication; after one additional word check normal release and published size one, with zero-count debug pattern in the read word.

implementation_id: V6

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T7

feature_ids: F7

requirement_ids: R-dv-027-007

stimulus: Observe prefetch before and after ready; while activate remains asserted, apply no strobe, a single-cycle strobe, continuous high, intermittent high/low, accesses beyond size, and address wraparound, then deassert activate.

expected: read_ready indicates a prefetched bank; after activate goes high, ready subsequently clears low. The read address increments after prefetching the first word; on each read_clock edge, the address advances when strobe is high and the address is less than size+1. The data output selects the synchronous RAM output when strobe was high in the preceding cycle, and otherwise selects the held value; the edge on which strobe changes from high to low latches the RAM output into the held value. Sustained high reads every cycle, and holding after low does not mean always returning the first word. size is provided when the bank is selected, rather than decremented with each strobe; do not determine that data is invalid from ready clearing low.

checker: Use an independent read-pointer/synchronous-RAM-latency/data-hold model to compare full four-state data and size after every clk edge; unwritten storage addresses retain undefined values, and errors in defined values must not be masked.

implementation_id: V7

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T8

feature_ids: F8

requirement_ids: R-dv-027-008

stimulus: Continue driving hsync pulses even with enable low and vsync low, varying line lengths, sustained low hsync, and frame row counts; apply reset_counts separately at line end, frame end, and mid-line.

expected: Every pixel edge with hsync high increments the current line's pixel count, without restriction by enable, memory_ready, or vsync. When hsync is low and the current pixel count is nonzero, that count is published to o_pixel_count and the frame row count is incremented, after which the current pixel count is cleared. When vsync is low, if the frame row count is >0 and greater than the existing o_row_count, the row count is published, and then the frame row count is cleared. i_reset_counts first clears both outputs, but end-of-line/end-of-frame publication on the same edge takes priority and overrides the clearing; the current internal pixel/row accumulations are not cleared by this. When low vsync and low hsync occur on the same edge, the increment for a nonzero end-of-line takes priority over clearing the internal frame row count. The 32-bit count is modulo 2^32.

checker: Independently track consecutive high hsync edges and publication history while vsync is low, predict the two 32-bit outputs according to old values and last-assignment priority, and perform four-state comparisons.

implementation_id: V8

source: native_pkg.sv:native_sequence.body/native_scoreboard.write

## T9

feature_ids: F9

requirement_ids: R-dv-027-009

stimulus: Change pixel inputs and enable during reset, start, writing, and bank waiting/release, covering each bank and pipeline phase.

expected: debug[0]=enable, [2:1] is the writable-bank bitmap, [4:3] is the pixel-side active bank, [5] is the current write strobe, [13:6]=pix_data, [14]=vsync, [15]=hsync, and [16]=busy; [31:17] is undriven and is Z in four-state simulation. The low-bit debug state follows the bank and pipeline contract above and does not grant the candidate permission to access internal state.

checker: An independent model generates the debug mapping; compare the input pass-through and Z upper bits, and compare the lower bits using independent bank history.

implementation_id: V9

source: native_pkg.sv:native_sequence.body/native_scoreboard.write
