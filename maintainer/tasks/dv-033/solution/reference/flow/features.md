# features

feature_id: F1

requirement_ids: ['R-dv-033-001']

module: user_io

definition: Fixed STRLEN=0, PS2DIV=100, ROM_DIRECT_UPLOAD=0. SS high resets the SPI bit/10-bit byte counters, MISO is Z, and the response is preloaded with A4; falling edges shift out bits MSB first, rising edges sample MOSI, and the 8th bit forms a byte. The SPI byte count saturates at 1023, and conf_addr is this count. The byte-completion toggle passes through two-stage synchronization in sys/sd and is processed when the two synchronization bits differ; the local byte counters in the two domains each saturate at 255 and clear to 0 after the end of SS is synchronized. Hold the input between bits, and allow completed bytes to span enough sys/sd edges to avoid losing toggle events; under this contract the SPI half-period is at least 50ns, the sys period is 10ns, the sd period is 14ns, and SS is high for at least 400ns. There is no global reset port.

interface: ['SPI_SS_IO', 'SPI_CLK', 'SPI_MOSI', 'SPI_MISO', 'clk_sys', 'clk_sd', 'conf_addr']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F2

requirement_ids: ['R-dv-033-002']

module: user_io

definition: At each byte end for command 14, conf_chr is sampled as the next response; STRLEN=0 uses the external RAM input. Responses after command 16 are, in order, {6,sd_conf,sd_sdhc,sd_wr[drive],sd_rd[drive]}, the 8-bit value of drive, the four LBA bytes from highest to lowest, then 0. drive=sd_rd[1]|sd_wr[1]; LBA/drive are latched at the end of the command byte, and subsequent changes do not affect this transaction's snapshot. The next response for command 18 is sd_din at that time. Subsequent responses for undefined commands are 0.

interface: ['conf_chr', 'conf_addr', 'SPI_MISO', 'sd_lba', 'sd_rd', 'sd_wr', 'sd_conf', 'sd_sdhc']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F3

requirement_ids: ['R-dv-033-003']

module: user_io

definition: Each payload of command 01 overwrites the control word: bits 1:0 are buttons, 3:2 are switches, 4 is scandoubler disable, 5 is ypbpr, and 6 is no_csync; bit 7 is ignored. 60–64 respectively update five 32-bit joysticks; the first four payloads write bits 7:0/15:8/23:16/31:24 in order, and other payloads are ignored; partial transactions modify only the bytes sent, uninitialized portions are X, and initialized portions not written retain their values.

interface: ['buttons', 'switches', 'scandoubler_disable', 'ypbpr', 'no_csync', 'joystick_0', 'joystick_1', 'joystick_2', 'joystick_3', 'joystick_4']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F4

requirement_ids: ['R-dv-033-004']

module: user_io

definition: For command 1A, only the low 3 bits of the first payload are the index, and index0/1 are valid; the second payload updates the X high byte, the third updates the Y low byte, and the rest are ignored. index2–7 do not update any analog joystick; for example, the low 3 bits of 8 are 0. A partial update preserves the other byte.

interface: ['joystick_analog_0', 'joystick_analog_1']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F5

requirement_ids: ['R-dv-033-005']

module: user_io

definition: Each payload of 15 overwrites the entire 32-bit status with an 8-bit value zero-extended; the first four payloads of 1E update the 32-bit status byte by byte in little-endian order, and the rest are ignored. Each payload of 21 writes the low 7 bits of core_mod. The first eight payloads of 22 update the 64-bit rtc byte by byte in little-endian order, with no BCD or date validation; extras are ignored. There are no relevant power-up initial values; portions retain their values after writes. A rise of status[0] flushes both serial read and write pointers simultaneously, and holding it at 1 inhibits serial writes.

interface: ['status', 'core_mod', 'rtc']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F6

requirement_ids: ['R-dv-033-006']

module: user_io

definition: Each payload of 05 enters keyboard processing; at the start of the first payload, pressed defaults to 1 and extended defaults to 0. E0 sets extended, and F0 clears pressed; an ordinary code emits key_code, with key_extended=previous extended AND not the first payload, and key_pressed=previous pressed OR the first payload. A prefix itself does not emit key_strobe; an ordinary code emits a one-cycle pulse on the processing sys edge, cleared on the next sys edge. The first ordinary code of a new transaction is always a non-extended make and does not inherit an old prefix.

interface: ['key_pressed', 'key_extended', 'key_code', 'key_strobe']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F7

requirement_ids: ['R-dv-033-007']

module: user_io

definition: The first four payloads of 70/71 are flags, X, Y, and Z, respectively. A single publication occurs when the fourth byte is processed: X is {flags[4],Xbyte}, Y is {flags[5],Ybyte}, Z is the low 4 bits of the payload, idx=the low bit of the command, and flags is retained in full. strobe is high for one cycle on that sys edge. Fewer than four bytes do not publish, and extra bytes do not publish again.

interface: ['mouse_flags', 'mouse_x', 'mouse_y', 'mouse_z', 'mouse_idx', 'mouse_strobe']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F8

requirement_ids: ['R-dv-033-008']

module: user_io

definition: The 17/18 commands assert sd_ack when received in the sd domain; 19 asserts sd_ack_conf. Each payload of 17/19 produces a one-cycle sd_dout_strobe and outputs that byte; the next sd edge clears strobe and increments the 9-bit address by 1, with the address saturating at 511 rather than wrapping around. After the end of SS is synchronized, ack and both strobes are cleared and the address is cleared to 0; sd_dout retains its last value. Concurrent SD prefetch and byte-processing events follow the priority rules in R-dv-033-009.

interface: ['sd_ack', 'sd_ack_conf', 'sd_dout', 'sd_dout_strobe', 'sd_buff_addr']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F9

requirement_ids: ['R-dv-033-009']

module: user_io

definition: The 18 command and subsequent payloads request the next sd_din. Command-byte processing asserts sd_din_strobe and increments the pre-edge address by 1 if it is below 511; the address is normally 0 at the start of a frame. Subsequent payload processing asserts strobe and increments only when the pre-edge address is below 511. The MISO response samples sd_din at the SPI byte end, independently of the sd-domain strobe. A rising edge of sd_wr[0] requests a prefetch that sets address 0 and asserts sd_din_strobe; a rise of sd_wr[1] alone does not request it. Concurrent events on one sd edge have the following priority: an address increment from the previous download strobe is overridden by prefetch; synchronized end of SS overrides both and clears the address and both strobes. Otherwise, an upload-byte address increment overrides a simultaneous prefetch, and uses the pre-edge address rather than the prefetched zero. For example, with pre-edge address 0, coincident command 18 processing and sd_wr[0] rise produce address 1. At pre-edge address 511 the upload increment is suppressed, so a simultaneous prefetch leaves address 0; command-byte processing still asserts strobe, whereas a payload at 511 adds no strobe of its own.

interface: ['sd_din', 'sd_din_strobe', 'sd_buff_addr', 'sd_wr', 'sd_ack', 'SPI_MISO']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F10

requirement_ids: ['R-dv-033-010']

module: user_io

definition: Each payload of 1C selects img_mounted[0/1] according to its least significant bit and sets it to 1; it clears by default on the next sd edge, and the two bits can pulse individually on consecutive events. The first four payloads of 1D write the 32-bit img_size in little-endian order; partial transactions preserve other bytes, and additional bytes are ignored. Mounting does not automatically clear size.

interface: ['img_mounted', 'img_size']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F11

requirement_ids: ['R-dv-033-011']

module: user_io

definition: A rise of serial_strobe writes serial_data into a 64-entry ring, with the write pointer modulo 64 and no full detection; equal read and write pointers indicate empty, so writing a full 64 entries appears empty. A rise of status[0] clears both pointers. 1B responses alternate according to byte-count parity: the first response after the command is the current read byte, followed by {1000000,available}, continuing to alternate data/flags; the read pointer advances only on the SPI falling edge at the end of a nonzero even-numbered byte and only if data is available. The data storage itself is not guaranteed to be 0 when empty.

interface: ['serial_data', 'serial_strobe', 'status', 'SPI_MISO']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.

feature_id: F12

requirement_ids: ['R-dv-033-012']

module: user_io

definition: The fixed RTL has no reset or initial values for the PS2 divider count, clock, transmit state, or FIFO pointers; these states remain unknown at native four-state startup, and valid serial frames cannot be promised on the four PS2 outputs. Do not force internal clocks or add reset to them. The keyboard/mouse structured event ports remain testable under the command contracts above; unknown PS2 states cannot be generalized to mean that other outputs need not be checked.

interface: ['ps2_kbd_clk', 'ps2_kbd_data', 'ps2_mouse_clk', 'ps2_mouse_data']

timing: Follow the native clock domains, edges, and valid windows specified in this item.

boundary: All boundaries and undefined domains fully listed in this item apply.
