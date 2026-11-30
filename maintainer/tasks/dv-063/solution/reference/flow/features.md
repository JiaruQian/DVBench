## F-001

requirement_ids: ["R-e1a3b2bbb3ae-001"]

module: AesCTR

definition: rst is an active-high asynchronous reset; after assertion, idle=1 and oBlock=0, the counter and captured plaintext are cleared, and current work is canceled. The generated round-key table is not cleared; encryption data is undefined when starting before a load has completed after power-up, and one load must complete before data is evaluated.

interface: ["clk", "rst", "load", "start", "key", "iv", "iBlock", "oBlock", "idle"]

timing: The edges and stable windows specified in this clause.

boundary: Deterministic binary inputs, native fixed port ranges; no additional guarantees are made for domains undefined by this clause.

## F-002

requirement_ids: ["R-e1a3b2bbb3ae-002"]

module: AesCTR

definition: A top-level load is accepted on a rising edge with idle=1 and load=1, sampling iv as the 128-bit counter; load takes priority over simultaneous start, and iBlock is not captured on this edge. Key expansion receives load independently of top-level idle. Following a normal single-cycle load from an idle key generator, idle returns to 1 on the 12th rising edge after acceptance. While busy the top level does not reload iv, but the key generator can accept load whenever it is not expanding; a top-level load does not itself guarantee that the key generator accepts that edge.

After reset the key generator is idle. An accepted key-generator load samples key as its working key and starts expansion; the next ten rising edges write round keys 1 through 10, one per edge, ignoring load on those ten edges. On the immediately following edge the generator is idle and can accept another load, but that particular acceptance preserves the previous round key 0. It still samples the new working key and generates round keys 1 through 10 from that new key. If this first idle edge instead has load=0, any later idle acceptance writes round key 0 from key as usual. Reset restores this usual acceptance behavior without clearing already written round keys. Consequently continuously asserted load can create a mixed table: the retained round key 0 and newly expanded round keys 1 through 10. These busy and sustained-load histories are legal.

interface: ["clk", "rst", "load", "start", "key", "iv", "iBlock", "oBlock", "idle"]

timing: The edges and stable windows specified in this clause.

boundary: Deterministic binary inputs, native fixed port ranges; no additional guarantees are made for domains undefined by this clause.

## F-003

requirement_ids: ["R-e1a3b2bbb3ae-003"]

module: AesCTR

definition: A normal start pulse is accepted on a rising edge with idle=1 and captures iBlock, using the counter value before that edge and the round-key table selected on each AES round. After a normal completed key load without intervening pass-through loads, this is standard AES-128 and ultimately oBlock=captured plaintext XOR AES(key,counter); after overlapping or sustained loads, use the table-update rules in R-e1a3b2bbb3ae-002 and R-e1a3b2bbb3ae-004 instead of assuming a single fresh AES key. The AES final-round result is formed on the 11th edge after acceptance; on the 13th edge, idle returns to 1 and the entire 128-bit counter is incremented by 1, with overflow wrapping modulo 2^128. The completed result is retained until a new operation or reset. Bytes are arranged in AES column-major order starting from [127:120]; the standard AES S-box, GF(2^8) modulo 0x11b, ShiftRows and MixColumns, and the standard 11 round keys are used.

interface: ["clk", "rst", "load", "start", "key", "iv", "iBlock", "oBlock", "idle"]

timing: The edges and stable windows specified in this clause.

boundary: Deterministic binary inputs, native fixed port ranges; no additional guarantees are made for domains undefined by this clause.

## F-004

requirement_ids: ["R-e1a3b2bbb3ae-004"]

module: AesCTR

definition: oBlock is always the current AES intermediate block XOR the plaintext captured by the top level, not just at the completion edge; the acceptance edge that starts AES first exposes the counter block, the 1st edge performs the initial key XOR, the 2nd through 10th edges perform 9 full rounds, and the 11th edge performs the final round omitting MixColumns. When the AES engine is idle, start starts it directly, independently of top-level idle, so busy-state/long start can restart AES before the top level returns to idle; the top level captures plaintext only when it is itself idle and load=0. During key expansion, the keys used for AES rounds are all 0; otherwise, written table entries are selected according to the current round number; when expansion is canceled by reset, unwritten table entries retain their old values.

interface: ["clk", "rst", "load", "start", "key", "iv", "iBlock", "oBlock", "idle"]

timing: The edges and stable windows specified in this clause.

boundary: Deterministic binary inputs, native fixed port ranges; no additional guarantees are made for domains undefined by this clause.
