task mdio_probe_reset();
  drive='0;
  vif.phy_enable=1;
  vif.phy_bad_ta=0;
  apply(drive,3);
  drive[38]=1;drive[39]=1;drive[37]=1;
  apply(drive,3);
  #1;
endtask
task mdio_probe_write(input bit [7:0] address,input bit [31:0] value);
  if(vif.pred_s_axi_awready !== 1'b1 || vif.pred_s_axi_wready !== 1'b1)
    `uvm_error("PROBE_READY","Independent expected AXI write channels were not idle")
  drive[48:41]=address;drive[36:5]=value;drive[4:1]=15;
  drive[40]=1;drive[0]=1;apply(drive,1);
  drive[40]=0;drive[0]=0;apply(drive,4);
  #1;
endtask
task mdio_probe_status();
  drive[37]=0;drive[57:50]=16;drive[49]=1;apply(drive,1);
  drive[49]=0;apply(drive,3);
  #1;
  if(vif.pred_s_axi_rvalid !== 1'b1 || vif.pred_s_axi_rdata !== 32'd2)
    `uvm_error("PROBE_VACUITY","Expected completed CPU frame and held sticky status")
  drive[37]=1;apply(drive,2);
  #1;
endtask
task mdio_concurrent_witnesses();
  int status_cases;
  int divider_cases;
  status_cases=0;divider_cases=0;
  for(int delay_cycles=118;delay_cycles<=130;delay_cycles++)begin
    mdio_probe_reset();
    mdio_probe_write(20,0);
    mdio_probe_write(0,32'h00010502);
    mdio_probe_write(4,32'h00009669);
    mdio_probe_write(12,1);
    apply(drive,delay_cycles);
    #1;
    mdio_probe_write(4,32'h00006996);
    apply(drive,30);
    #1;
    mdio_probe_status();
    status_cases++;
  end
  for(int initial_divider=15;initial_divider<=63;initial_divider=initial_divider*2+1)begin
    for(int phase_delay=2;phase_delay<=8;phase_delay+=2)begin
      mdio_probe_reset();
      mdio_probe_write(20,initial_divider);
      mdio_probe_write(0,32'h00010702);
      mdio_probe_write(4,32'h0000a55a);
      mdio_probe_write(12,1);
      apply(drive,phase_delay);
      #1;
      mdio_probe_write(20,0);
      apply(drive,300);
      #1;
      mdio_probe_status();
      divider_cases++;
    end
  end
  if(status_cases!=13 || divider_cases!=12)
    `uvm_error("PROBE_VACUITY","Concurrent status/divider witness set incomplete")
  mdio_probe_reset();
endtask
// Public-port overlap case, retaining the native 2,000,000-cycle wait.
task mdio_init_overlap_witness();
  mdio_probe_reset();
  mdio_probe_write(20,20000);
  mdio_probe_write(0,32'h00010502);
  mdio_probe_write(4,32'h00009669);
  mdio_probe_write(12,1);
  drive[58]=1;apply(drive,2600000);#1;
  if(vif.init_fail_o !== 1'b1 || vif.init_done_o !== 1'b0)
    `uvm_error("INIT_OVERLAP","CPU completion must be consumed by the lost initialization request")
  mdio_probe_reset();
endtask
// Exercise the whole legal register and frame data domains without changing timing.
task mdio_domain_witnesses();
  mdio_probe_reset();
  for(int a=0;a<256;a++)begin
    mdio_probe_write(a,0);
    drive[57:50]=a;drive[49]=1;apply(drive,1);
    drive[49]=0;apply(drive,4);
  end
  for(int a=12;a<=20;a+=4)begin
    drive[48:41]=a;drive[36:5]=7;drive[4:1]=0;
    drive[40]=1;drive[0]=1;apply(drive,1);
    drive[40]=0;drive[0]=0;apply(drive,4);
  end
  drive[58]=1;apply(drive,20);
  drive[57:50]=16;drive[49]=1;apply(drive,1);drive[49]=0;apply(drive,4);
  drive[58]=0;apply(drive,20);
  for(int bit_number=0;bit_number<16;bit_number++)begin
    mdio_probe_write(20,16'hffff ^ (1<<bit_number));
    drive[57:50]=20;drive[49]=1;apply(drive,1);
    drive[49]=0;apply(drive,4);
  end
  mdio_probe_write(20,0);
  for(int a=0;a<32;a++)begin
    mdio_probe_write(0,32'h10000 | (a<<8) | (31-a));
    mdio_probe_write(4,16'ha55a ^ (1<<(a%16)));
    mdio_probe_write(12,1);apply(drive,150);
  end
  // The full divider range is legal. One slow frame toggles all counter bits.
  mdio_probe_write(20,65535);
  mdio_probe_write(12,1);apply(drive,8400000);
  mdio_probe_reset();
endtask
