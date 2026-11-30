## F-001
requirement_ids: R-dv-036-001
module: mdio_controller_sim_model
definition: Active-low resetn asynchronously clears AXI holding state and responses, clears the register configuration to zero, and sets divider=35. AW and W are accepted independently and in either order; an OKAY write response is generated once both have been received, and the response is held under backpressure. An OKAY read response is generated one cycle after AR is accepted, and read data and valid are held until the handshake. The MDIO master resets on a clock edge with resetn low.
interface: s_axi_lite_clk, s_axi_lite_resetn, s_axi_awaddr, s_axi_awvalid, s_axi_awready, s_axi_wdata, s_axi_wstrb, s_axi_wvalid, s_axi_wready, s_axi_bresp, s_axi_bvalid, s_axi_bready, s_axi_araddr, s_axi_arvalid, s_axi_arready, s_axi_rdata, s_axi_rresp, s_axi_rvalid, s_axi_rready
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-002
requirement_ids: R-dv-036-002
module: mdio_controller_sim_model
definition: 0x00 provides read/write access to PHY address[4:0], REG address[12:8], and write_not_read[16], controlled by WSTRB0/1/2 respectively; 0x04 is 16-bit write data, and 0x14 is the 16-bit divider, both written according to the low two byte enables. 0x08 provides read-only MDIO read data, 0x0C reads as zero, and unknown addresses read as zero with no side effects on writes.
interface: s_axi_awaddr, s_axi_wdata, s_axi_wstrb, s_axi_araddr, s_axi_rdata
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-003
requirement_ids: R-dv-036-003
module: mdio_controller_sim_model
definition: Writing bit0 in byte 0 of 0x0C starts a CPU transaction when idle. The 64-bit write frame consists, in order, of 32 ones, ST=01, OP=01, 5-bit PHY, 5-bit REG, TA=10, and 16-bit data, MSB first. With a stable divider, MDC toggles every divider+1 source clock cycles and is 0 when idle; MDIO is driven throughout the write frame and released upon completion. The divider is live during a frame: changing it preserves the elapsed count of the current half-period, and the next source edge toggles MDC if that pre-edge count is greater than or equal to the new divider. Frame direction, PHY/register address and write data are captured at the accepted start and remain fixed for that frame.
interface: s_axi_awaddr, s_axi_wdata, s_axi_wstrb, mdio_io, mdc_o, s_axi_lite_clk
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-004
requirement_ids: R-dv-036-004
module: mdio_controller_sim_model
definition: The read frame has OP=10, and the master releases MDIO during both TA bits and the 16 data bits; the second TA should be 0, otherwise an error is generated. The 16-bit data is shifted in on MDC rising edges. At 0x10, bit1 is sticky CPU completion and bit2 is sticky CPU error; writing 1 in byte 0 clears the corresponding bit individually, and other bits are not cleared; bit0 is actually busy AND init_active, and this bit remains 0 while only a CPU transaction is busy and initialization/polling is inactive. If the sequencer becomes active during an existing CPU frame, bit0 is 1 while both busy and init_active are 1; bit0 does not identify which requester originally launched that frame.

The complete 0x10 read layout is: bits31:10 read zero; bit9 is PHY link valid; bit8 is PHY full-duplex; bits7:6 are PHY speed; bit5 is PHY link; bit4 is initialization failure; bit3 is initialization done; bit2 is sticky CPU error; bit1 is sticky CPU completion; and bit0 is busy AND init_active. A successful PHY register 0x11 poll copies response bits15:14 to status bits7:6, response bit13 to status bit8, and response bit10 to status bit5, and sets status bit9. Read data captures these fields when the AXI read response is produced and stays stable until its handshake. W1C writes at 0x10 affect only bits1 and2 with WSTRB0 enabled.
interface: mdio_io, mdc_o, s_axi_rdata, s_axi_araddr, s_axi_awaddr, s_axi_wdata, s_axi_wstrb
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-005
requirement_ids: R-dv-036-005
module: mdio_controller_sim_model
definition: A new START is ignored while a CPU transaction is busy and initialization/polling is inactive. A START while initialization/polling is active records one pending request; it executes when both the master and the sequencer are inactive, using the then-current CPU register configuration. Multiple pending START writes coalesce. Initialization accepts a rising edge of init_go_i only while idle or failed; rising edges during configuration or polling do not restart it. A low init_go_i cancels at an initialization wait or polling wait, but does not abort an already issued frame. The sequencer does not wait for an existing CPU transaction before issuing its one-cycle MDIO request. If the master is still busy on that issue cycle, the request is lost; the sequencer then consumes the next completion and read-data value from that existing transaction as the result of its own requested operation. This applies both to initialization and to a poll overlapping a CPU transaction.
interface: init_go_i, init_done_o, init_fail_o, mdio_io, mdc_o, s_axi_awaddr, s_axi_wdata, s_axi_wstrb
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-006
requirement_ids: R-dv-036-006
module: mdio_controller_sim_model
definition: After an accepted init_go_i rising edge, wait INIT_WAIT_CYCLES countdown cycles, followed by the wait-to-issue cycle; the first operation requests a read of PHY2 register 3. Subject to the overlap behavior in R-dv-036-005, require the completed read-data upper 12 bits to be A23, otherwise fail. In particular, a CPU write still busy on this first issue cycle completes with read-data zero, so initialization fails without transmitting an identity-read frame. On success, in order, read MMD 0x1F address 006E and record bit11, read Clause22 register 10, then write that register with (old AND NOT(C400 OR (strap11?0800:0000))) OR 4000; read MMD address 0031 and write back old AND FF7F; read MMD address 0032 and write back (old AND FFFE) OR 0003; finally write MMD address 0086 with 0067, namely RX/TX delay codes 7/6. All numbers are hexadecimal. Each MMD indirect read or write sequentially writes Clause22 registers 0D=001F, 0E=target address, and 0D=401F, then finally reads or writes 0E. An incorrect TA on an accepted initialization read is remembered through completion and causes initialization to fail.
interface: init_go_i, init_done_o, init_fail_o, mdio_io, mdc_o
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.

## F-007
requirement_ids: R-dv-036-007
module: mdio_controller_sim_model
definition: After successful initialization, done is held; first wait 1000 cycles before reading PHY register 0x11, then poll at intervals of INIT_POLL_CYCLES. On success, take bit10 as link, and map speed 15:14 and duplex 13 to the status register; a link change outputs a single-cycle change pulse. A polling error clears valid/link, and also emits change if the previous link=1. A low init_go_i is acted on in the polling wait: return to idle, then clear link valid/link on the following clock, pulsing change if link was 1. If low arrives during an active poll, that poll finishes first. Speed and duplex retain their last sampled values when link becomes invalid. Poll requests are also subject to R-dv-036-005 if a CPU transaction is still busy when the poll is issued.
interface: init_go_i, init_done_o, init_fail_o, phy_link_o, phy_link_change_o, s_axi_rdata, mdio_io, mdc_o
timing: Timing conditions, delays, and valid windows are as stated in this item's definition.
boundary: Use the public legal inputs and fixed parameters; see definition for all boundaries.
