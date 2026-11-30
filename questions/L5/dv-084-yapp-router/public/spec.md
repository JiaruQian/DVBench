# Three-channel YAPP router functional specification

This task fixes the parameterless top level to yapp_router, without defining the optional interrupt-port macro or memory error-injection macro. Verify the complete design according to the externally observable behavior below. Drive only through public ports; both configuration and data channels must be verified.

## R-YAPP-001 Clock, reset, and observation windows

The falling edge of clock accepts input bytes and host accesses and advances queues; header-derived counting and its interrupt events additionally follow the between-edge behavior in R-YAPP-009; outputs data_N and data_vld_N update after the rising edge. reset is an active-high asynchronous reset that immediately clears error, the three data_vld, in-flight packets, queues, counts, and interrupts, and restores configuration to max=63, enable=1, ien=0. Release it away from clock edges. The value of data_N when data_vld_N=0 is not guaranteed, and RW memory is not initialized by reset.

## R-YAPP-002 Packet format and routing

The low 2 header bits specify destination 0/1/2, with 3 illegal; the high 6 bits specify length. Send the header, length payload bytes, and one checksum byte sequentially, all while in_data_vld=1, then set valid=0 and in_data=0 for at least one falling edge. The length field only determines header legality and does not automatically terminate the packet. The legal range is 1..max; all valid bytes of a legal packet are sent in order only to the destination channel. Legal-length packets are still forwarded normally when enable.bit0=0; this must not be treated as a general routing disable.

## R-YAPP-003 Illegal packets and priority

Header address 3 takes priority over a length error; packets with address 3, length 0, or length greater than max are discarded in full from the header until valid is deasserted, without writing to any output queue. The discard state does not perform the end-of-packet error comparison; an illegal-address event contributes only to the illegal count, not the length count. A new packet may begin after a falling edge with valid=0.

## R-YAPP-004 Input backpressure

A header is accepted only when the destination output queue is empty; otherwise, in_suspend asserts with the valid header. Non-destination queues do not block that header. Once packet transfer has begun, in_suspend indicates that the destination 16-byte queue is full. The source holds valid and the current byte during suspension and advances only once after resumption. Finally deasserting valid must wait until the preceding valid byte has been accepted; a packet must not end during input suspension.

## R-YAPP-005 Output queues and valid timing

Each channel has an independent 16-byte capacity. suspend_N=0 allows dequeueing on falling edges, while =1 prevents dequeueing. After a rising edge, data_N presents the byte at the current read position; data_vld_N is 1 when nonempty except when only one byte remains and there is no current write, so the extra trailing in_data byte written at termination with valid=0 is not delivered as valid packet data. Suspension does not force data_vld to 0; the consumer records a byte only when not suspended and valid. For simultaneous write and read to an empty queue, the byte is stored without dequeueing; for a nonempty queue, write and read each advance once.

## R-YAPP-006 Checksum and error

On every falling edge with valid=1 and no input suspension, in_data is XORed into the accumulator, including the header, payload, valid checksum byte, and inputs of discarded packets; when valid=0 and packet transfer was just in progress, the accumulator is compared with in_data of that cycle, and if unequal, error=1. The recommended valid checksum byte is the XOR of the header and payload, with in_data=0 on the terminating cycle. After an error, the next accepted byte or ordinary idle cycle clears error. Good packets do not report an error, and packets with bad checksums are still forwarded.

## R-YAPP-007 Host bus and address space

When hen=1, hwr_rd=0 performs a read and =1 performs a write on the falling edge. Before each access, leave at least one falling edge with hen=0 to release the DUT's old read drive; the host releases hdata only for reads and drives 8 bits for writes. Sample stably after the read and before the next falling edge. The range is 1000..2FFF; block 1000 maps registers, 1010..1050 maps read-only capture, and 1100..11FF maps RW memory. Unmapped registers return Z; other undecoded addresses retain the previous driven value, which is Z when using the independent-access protocol above. A read-to-write transition without an idle gap can cause contention and is not a legal drive sequence for this task. While external reset is asserted or software full-reset bit0 is held at1, the DUT drives hdata=00 after the reset/falling-edge update, including idle periods and all read addresses. In that state a read of100C also returns00 and does not show the retained bit0. A host write00 to100C releases the software reset; do not drive a nonzero host byte against the reset-time zero bus driver. Normal read and idle-Z behavior resumes on subsequent falling edges after reset release.

## R-YAPP-008 Configuration registers

1000 controls maximum length in the low 6 bits, reads 0 in the high 2 bits, and resets to 63. 1001 enable bits are bit7=illegal-address count, 6/5/4=destination 2/1/0 counts, 2=length-error count, 1=checksum-error count, and 0=routing flag; bit3 is ignored and reads 0, and the reset value is 01. 1002 contains interrupt enables in the low 3 bits (illegal/length/checksum), with high bits 0 and reset value 0. Only header-length legality changes with max; there are no top-level parameters.

## R-YAPP-009 Counts and snapshots

1004/1005/1006 are checksum/length/illegal error counts; 1009/A/B are packet counts for destinations 0/1/2, read-only 8-bit values that reset to 0. They accumulate only when the corresponding enable=1 and the corresponding reset domain is not held in reset. Header-derived counts are event-sensitive rather than one increment per accepted packet. While waiting for a header with in_data_vld=1, header evaluation runs when in_data or in_data_vld changes, when the configured maximum length changes, when the selected destination queue changes between empty/nonempty or full/not-full, or when packet processing returns to the header-wait phase. Each such evaluation increments the illegal-address count for destination3, otherwise the length-error count for length0 or length above max, otherwise the selected destination count if that queue is empty. Address-error priority and the corresponding count-enable and selective-reset gates apply on each evaluation. Changing only an enable or selective-reset field does not itself reevaluate a header. Separate changes that settle before the same accepting falling edge can therefore produce multiple increments; holding a value without a triggering event does not add increments. Input data must still remain stable during suspension. Checksum counts increment only at the falling-edge end-of-packet comparison. Counter increments become visible after event updates settle and then pass through the host snapshots. Host-visible values pass through falling-edge snapshots; allow at least 3 idle falling edges before reading. When internal accumulation exceeds 255 and wraps, visible registers accept only larger values and are not guaranteed to return to zero until cleared by reset.

## R-YAPP-010 Interrupts and W1C

1003 reads status in the low 3 bits and 0 in the high 5 bits. A corresponding event sets its status only when both error-count enable and interrupt enable are active; a valid checksum error can still set error even when interrupts are disabled. Status persists until reset or write-one-to-clear; W1C requires the corresponding interrupt enable to remain 1 and the status to be set already. Writing 0 or writing a disabled bit does not clear other status bits. Resetting the interrupt domain clears both status and enables. Leave at least 3 falling edges before and after reads and writes for the status mirror to stabilize.

## R-YAPP-011 Most recent packet capture

100D reads the length from the high 6 bits of the first byte of the most recently accepted stream; 1010..1050 is a 65-byte read-only capture that resets to zero. Capture follows all valid, unsuspended input, including illegal/discarded packets, and registered data is written on the subsequent falling edge: the first byte sets the index to 0 and extracts the length, and subsequent indices increase to length+1 and then remain at that position, with subsequent bytes overwriting the final position. A shorter new packet does not clear the old tail. A RAM-domain reset clears the capture but not the most recent length; allow at least 3 idle falling edges before reading. The terminating cycle is not a generally reliable source of an additional checksum capture.

## R-YAPP-012 RW storage and selective reset

1100..11FF is 256 bytes of byte-wise RW storage; initially unwritten contents are not guaranteed, and external/software reset does not clear this RW storage. 100C uses only the low 5 bits. Bits 4:1 clear on external reset and while bit0 holds the router in reset; otherwise the fields retain their values until rewritten. Bit0 has no guaranteed power-up value, is not cleared by external reset, and becomes known when software writes it (write 00 to establish a released state). After a write of bit0=1, writing bit0=0 is required to release it: bit0 resets the entire router (FIFO/configuration/error and address counts/interrupts/capture) and requires writing 0 to release; bit1 continuously clears error counts, bit2 continuously clears address counts, bit3 clears interrupt status and enables, and bit4 clears capture RAM without clearing the most recent length. The individual independent domains do not prevent legal packet forwarding. During full reset the host read bus is00, even for100C; the retained bit0 is observable through continued reset behavior until the explicit00 write, not through the read value while reset is held.
