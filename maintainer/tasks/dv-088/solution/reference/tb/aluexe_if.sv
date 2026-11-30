`timescale 1ns/1ps
interface aluexe_if;
logic nvdla_core_clk;
logic nvdla_core_rstn;
logic bdma2csb_resp_valid;
logic [33:0] bdma2csb_resp_pd;
logic [1:0] bdma2glb_done_intr_pd;
logic bdma2mcif_rd_cdt_lat_fifo_pop;
logic bdma2mcif_rd_req_valid;
logic bdma2mcif_rd_req_ready;
logic [78:0] bdma2mcif_rd_req_pd;
logic bdma2mcif_wr_req_valid;
logic bdma2mcif_wr_req_ready;
logic [514:0] bdma2mcif_wr_req_pd;
logic csb2bdma_req_pvld;
logic csb2bdma_req_prdy;
logic [62:0] csb2bdma_req_pd;
logic mcif2bdma_rd_rsp_valid;
logic mcif2bdma_rd_rsp_ready;
logic [513:0] mcif2bdma_rd_rsp_pd;
logic mcif2bdma_wr_rsp_complete;
logic [31:0] pwrbus_ram_pd;
logic dla_clk_ovr_on_sync;
logic global_clk_ovr_on_sync;
logic tmc2slcg_disable_clock_gating;
logic expected_bdma2csb_resp_valid;
logic [33:0] expected_bdma2csb_resp_pd;
logic [1:0] expected_bdma2glb_done_intr_pd;
logic expected_bdma2mcif_rd_cdt_lat_fifo_pop;
logic expected_bdma2mcif_rd_req_valid;
logic [78:0] expected_bdma2mcif_rd_req_pd;
logic expected_bdma2mcif_wr_req_valid;
logic [514:0] expected_bdma2mcif_wr_req_pd;
logic expected_csb2bdma_req_prdy;
logic expected_mcif2bdma_rd_rsp_ready;
logic [635:0] actual_bus,expected_bus;
assign actual_bus={bdma2csb_resp_valid,bdma2csb_resp_pd,bdma2glb_done_intr_pd,bdma2mcif_rd_cdt_lat_fifo_pop,bdma2mcif_rd_req_valid,bdma2mcif_rd_req_pd,bdma2mcif_wr_req_valid,bdma2mcif_wr_req_pd,csb2bdma_req_prdy,mcif2bdma_rd_rsp_ready};
assign expected_bus={expected_bdma2csb_resp_valid,expected_bdma2csb_resp_pd,expected_bdma2glb_done_intr_pd,expected_bdma2mcif_rd_cdt_lat_fifo_pop,expected_bdma2mcif_rd_req_valid,expected_bdma2mcif_rd_req_pd,expected_bdma2mcif_wr_req_valid,expected_bdma2mcif_wr_req_pd,expected_csb2bdma_req_prdy,expected_mcif2bdma_rd_rsp_ready};
task drive(input logic [617:0] value);
{nvdla_core_rstn,bdma2mcif_rd_req_ready,bdma2mcif_wr_req_ready,csb2bdma_req_pvld,csb2bdma_req_pd,mcif2bdma_rd_rsp_valid,mcif2bdma_rd_rsp_pd,mcif2bdma_wr_rsp_complete,pwrbus_ram_pd,dla_clk_ovr_on_sync,global_clk_ovr_on_sync,tmc2slcg_disable_clock_gating}=value;
endtask
bit hardening_active=0;
logic [31:0] random_state;
integer seed_value,phase_index,block_index,operation_index;
logic write_register,read_register;
logic [9:0] selected_register;
logic [31:0] register_value;
function automatic logic [31:0] next_random(input logic [31:0] value);
  next_random={value[30:0],value[31]^value[21]^value[1]^value[0]};
endfunction
task prepare_hardening(input integer index);
  hardening_active=1;
  drive('0);
  nvdla_core_rstn=index>=2 && index<65798;
  bdma2mcif_rd_req_ready=1;
  bdma2mcif_wr_req_ready=1;
  dla_clk_ovr_on_sync=1;
  global_clk_ovr_on_sync=1;
  tmc2slcg_disable_clock_gating=1;
  write_register=0;selected_register=0;register_value=0;
  if(index>=4 && index<40 && (index-4)%3==0) begin
    selected_register=10'((index-4)/3);write_register=1;
    case(selected_register)
      0:register_value=32'h00001000;
      1:register_value=32'h00000001;
      2:register_value=32'h00008000;
      3:register_value=32'h00000002;
      5:register_value=3;
      6:register_value=65536;
      7,8:register_value=32;
      10,11:register_value=32'h01000000;
      default:register_value=0;
    endcase
  end else if(index==44) begin
    write_register=1;selected_register=12;register_value=1;
  end else if(index==50) begin
    write_register=1;selected_register=13;register_value=1;
  end
  csb2bdma_req_pvld=write_register;
  csb2bdma_req_pd={7'b0,1'b0,write_register,register_value,12'b0,selected_register};
endtask
integer performance_phase,performance_group;
bit performance_active=0;
task prepare_performance(input integer index);
  performance_active=1;
  performance_group=index/67000;
  performance_phase=index%67000;
  hardening_active=0;
  drive('0);
  nvdla_core_rstn=performance_phase>=2;
  bdma2mcif_rd_req_ready=1;
  bdma2mcif_wr_req_ready=performance_phase>=66200;
  dla_clk_ovr_on_sync=1;
  global_clk_ovr_on_sync=1;
  tmc2slcg_disable_clock_gating=1;
  mcif2bdma_rd_rsp_valid=performance_phase==100 || performance_phase==120;
  mcif2bdma_rd_rsp_pd={2'b01,{16{32'ha55ac33c}}};
  mcif2bdma_wr_rsp_complete=performance_phase==66400;
  write_register=0;read_register=0;selected_register=0;register_value=0;
  if(performance_phase>=4 && performance_phase<52 && (performance_phase-4)%3==0) begin
    selected_register=10'((performance_phase-4)/3);write_register=1;
    case(selected_register)
      0:register_value=32'h00001000;
      2:register_value=32'h00008000;
      5:register_value=3;
      6:register_value=1;
      7,8,10,11:register_value=32;
      15:register_value=1;
      default:register_value=0;
    endcase
  end else if(performance_phase==60) begin
    write_register=1;selected_register=12;register_value=1;
  end else if(performance_phase==66) begin
    write_register=1;selected_register=10'(13+performance_group);register_value=1;
  end else if(performance_phase>=66500 && performance_phase<66512 && (performance_phase-66500)%3==0) begin
    read_register=1;selected_register=10'(17+2*performance_group+(performance_phase-66500)/6);
  end
  csb2bdma_req_pvld=write_register||read_register;
  csb2bdma_req_pd={7'b0,1'b0,write_register,register_value,12'b0,selected_register};
endtask
task prepare(input integer index);
  if(index>=580728)begin prepare_ack_patterns(index-580728);return;end
  if(index>=400504)begin prepare_context_patterns(index-400504);return;end
  if(index>=334968)begin prepare_queue_patterns(index-334968);return;end
  if(index>=203896) begin prepare_stress(index-203896);return;end
  if(index>=69896) begin prepare_performance(index-69896);return;end
  if(index>=4096) begin prepare_hardening(index-4096);return;end
  if(index==0) begin
    if(!$value$plusargs("SEED=%d",seed_value))
      if(!$value$plusargs("ntb_random_seed=%d",seed_value)) seed_value=1;
    random_state=32'h6d5a24c3^seed_value;
  end
  random_state=next_random(random_state);
  phase_index=index%1024;block_index=index/1024;
  nvdla_core_rstn=phase_index>=2;
  dla_clk_ovr_on_sync=random_state[0];global_clk_ovr_on_sync=random_state[1];tmc2slcg_disable_clock_gating=random_state[2];
  pwrbus_ram_pd=random_state;
  bdma2mcif_rd_req_ready=phase_index%11!=4;
  bdma2mcif_wr_req_ready=!(phase_index>=160&&phase_index<230)&&phase_index%13!=7;
  mcif2bdma_rd_rsp_valid=phase_index>=180&&phase_index<900&&random_state[3];
  mcif2bdma_rd_rsp_pd={random_state[5:4],{8{random_state,~random_state}}};
  mcif2bdma_wr_rsp_complete=phase_index>=300&&phase_index%13==3;
  write_register=0;read_register=0;selected_register=0;register_value=0;
  if(phase_index>=4&&phase_index<52&&((phase_index-4)%3==0)) begin
    selected_register=10'((phase_index-4)/3);write_register=1;
    case(selected_register)
      0:register_value=32'h102034a0+32'(block_index*32);
      1:register_value=32'h07654321;
      2:register_value=32'hf2345680+32'(block_index*64);
      3:register_value=32'h01234567;
      4:register_value=32'(block_index%4);
      5:register_value=3;
      6,9:register_value=0;
      7:register_value=32'h000003a0;
      8:register_value=32'h00000260;
      10:register_value=32'h00002e20;
      11:register_value=32'h000053a0;
      15:register_value=1;
      default:register_value=0;
    endcase
  end else if(phase_index>=64&&phase_index<130&&((phase_index-64)%3==0)) begin
    selected_register=12;register_value=1;write_register=1;
  end else if(phase_index==140) begin
    selected_register=16;read_register=1;
  end else if(phase_index==150) begin
    selected_register=10'(13+block_index%2);register_value=1;write_register=1;
  end else if(phase_index>=350&&phase_index<374&&((phase_index-350)%3==0)) begin
    operation_index=(phase_index-350)/3;write_register=1;
    case(operation_index)
      0:begin selected_register=4;register_value=32'(4+block_index%3);end
      1:begin selected_register=6;register_value=32'(1+block_index%2);end
      2:begin selected_register=9;register_value=1;end
      3:begin selected_register=12;register_value=1;end
      4:begin selected_register=0;register_value=32'hffffffe0;end
      5:begin selected_register=12;register_value=1;end
      6:begin selected_register=10'(14-block_index%2);register_value=1;end
      default:begin selected_register=4;register_value=0;end
    endcase
  end else if(phase_index>=400&&phase_index%3==0) begin
    selected_register=10'(random_state[12:8]%24);read_register=1;
  end
  csb2bdma_req_pvld=write_register||read_register;
  csb2bdma_req_pd={random_state[6:0],random_state[7],write_register,register_value,12'(random_state[23:12]),selected_register};
endtask

// Legal port-only peer for additional full-width descriptor/data histories.
bit stress_active=0;
integer stress_debt=0,stress_write_left=0,stress_ack_debt=0;
bit stress_ack_needed=0,stress_rsp_accepted=0;
always @(posedge nvdla_core_clk) begin
  if(stress_active) begin
    stress_rsp_accepted=mcif2bdma_rd_rsp_valid && mcif2bdma_rd_rsp_ready;
    if(!nvdla_core_rstn) begin
      stress_debt=0;stress_write_left=0;stress_ack_debt=0;stress_ack_needed=0;stress_rsp_accepted=0;
    end else begin
      if(bdma2mcif_rd_req_valid && bdma2mcif_rd_req_ready)
        stress_debt=stress_debt+(int'(bdma2mcif_rd_req_pd[76:64])/2)+1;
      if(stress_rsp_accepted) stress_debt=stress_debt-1;
      if(mcif2bdma_wr_rsp_complete && stress_ack_debt>0) stress_ack_debt--;
      if(bdma2mcif_wr_req_valid && bdma2mcif_wr_req_ready) begin
        if(!bdma2mcif_wr_req_pd[514]) begin
          stress_write_left=(int'(bdma2mcif_wr_req_pd[76:64])/2)+1;
          stress_ack_needed=bdma2mcif_wr_req_pd[77];
        end else begin
          stress_write_left--;
          if(stress_write_left==0 && stress_ack_needed) stress_ack_debt++;
        end
      end
    end
  end
end

task prepare_stress(input integer index);
  integer block,phase;
  logic [513:0] retained_data;
  bit retained_valid;
  block=index/16384;phase=index%16384;
  stress_active=1;hardening_active=0;performance_active=0;
  retained_valid=mcif2bdma_rd_rsp_valid;retained_data=mcif2bdma_rd_rsp_pd;
  random_state=next_random(random_state);
  drive('0);
  nvdla_core_rstn=phase>=2;
  bdma2mcif_rd_req_ready=phase%31<24;
  bdma2mcif_wr_req_ready=phase>=400 && phase%29<22;
  pwrbus_ram_pd=random_state;
  dla_clk_ovr_on_sync=random_state[0];global_clk_ovr_on_sync=random_state[1];tmc2slcg_disable_clock_gating=random_state[2];
  if(phase>=2) begin
    if(retained_valid && !stress_rsp_accepted) begin
      mcif2bdma_rd_rsp_valid=1;mcif2bdma_rd_rsp_pd=retained_data;
    end else if(stress_debt>0 && phase%17<14) begin
      mcif2bdma_rd_rsp_valid=1;
      for(integer word=0;word<16;word++) mcif2bdma_rd_rsp_pd[word*32+:32]=$urandom;
      mcif2bdma_rd_rsp_pd[513:512]=random_state[3:2];
    end
    mcif2bdma_wr_rsp_complete=stress_ack_debt>0 && phase%11==0;
  end
  write_register=0;read_register=0;selected_register=0;register_value=0;
  if(phase>=4 && phase<52 && (phase-4)%3==0) begin
    selected_register=10'((phase-4)/3);write_register=1;
    case(selected_register)
      0,1,2,3: register_value=(block%2==0)?32'hffffffff:32'h5555aaaa;
      4:case(block) 0:register_value=0;1:register_value=1;2:register_value=7;3:register_value=8191;4:register_value=8190;5:register_value=4095;6:register_value=4096;default:register_value=3;endcase
      5:register_value=3;
      6:register_value=(block==0)?24'hffffff:((block==7)?1:0);
      9:register_value=(block==1)?24'hffffff:((block==7)?1:0);
      7,8,10,11:register_value=(block%2==0)?32'hffffffe0:32'haaaa5540;
      15:register_value=1;
      default:register_value=0;
    endcase
  end else if(phase==60) begin
    write_register=1;selected_register=12;register_value=1;
  end else if(phase==66) begin
    write_register=1;selected_register=10'(13+block%2);register_value=1;
  end else if(phase>=200 && phase%13==0) begin
    read_register=1;selected_register=10'((phase/13)%24);
  end
  csb2bdma_req_pvld=write_register||read_register;
  csb2bdma_req_pd={7'b0,1'b1,write_register,register_value,12'b0,selected_register};
endtask

task prepare_queue_patterns(input integer index);
 integer phase,block,slot,step;
 prepare_stress(index);
 phase=index%16384;block=index/16384;
 // Queue legal descriptors before launch; preserve RAM across reset between patterns.
 bdma2mcif_wr_req_ready=phase>=5000 && phase%29<22;
 write_register=0;read_register=0;selected_register=0;register_value=0;
 if(phase>=4 && phase<1204) begin
  slot=(phase-4)/60;step=(phase-4)%60;
  if(step<48 && step%3==0) begin
   selected_register=10'(step/3);write_register=1;
   case(selected_register)
    0,1,2,3:register_value=block[0]?32'b0:32'hffffffff;
    4:register_value=block[0]?13'd0:13'd8191;
    5:register_value=3;
    7,8,10,11:register_value=block[0]?32'b0:32'hffffffe0;
    12:register_value=1;
    15:register_value=1;
    default:register_value=0;
   endcase
  end
 end else if(phase==1300)begin
  write_register=1;selected_register=10'(13+block%2);register_value=1;
 end else if(phase>=2000 && phase%13==0)begin
  read_register=1;selected_register=10'((phase/13)%24);
 end
 csb2bdma_req_pvld=write_register||read_register;
 csb2bdma_req_pd={7'b0,1'b1,write_register,register_value,12'b0,selected_register};
endtask

// Fill distinct physical queue positions using native descriptors. A long final
// descriptor is abandoned by a legal reset; RAM payload intentionally survives.
task prepare_context_patterns(input integer index);
 integer phase,block,slot,step,target;
 bit ones,cv;
 prepare_stress(index);
 phase=index%4096;block=index/4096;target=1+(block/2)%20;
 ones=!block[0];cv=block>=40;
 nvdla_core_rstn=phase>=2;
 bdma2mcif_rd_req_ready=1;
 bdma2mcif_wr_req_ready=phase>=3000;
 // Keep the store waiting while native load descriptors populate the context RAM.
 // No response is withdrawn under backpressure: the first response is delayed.
 if(phase<3000)mcif2bdma_rd_rsp_valid=0;
 write_register=0;read_register=0;selected_register=0;register_value=0;
 if(phase>=4 && phase<4+60*(target+1))begin
  slot=(phase-4)/60;step=(phase-4)%60;
  if(step<48 && step%3==0)begin
   selected_register=10'(step/3);write_register=1;
   case(selected_register)
    0,1,2,3:register_value=ones?32'hffffffff:32'b0;
    4:register_value=(slot==target && ones)?8191:0;
    5:register_value=cv?32'(block%3):3;
    6,9:register_value=(slot==target && ones)?24'hffffff:0;
    7,8,10,11:register_value=ones?32'hffffffe0:0;
    12,15:register_value=1;
    default:register_value=0;
   endcase
  end
 end else if(phase==1400)begin
  selected_register=10'(13+block%2);write_register=1;register_value=1;
 end else if(phase>=1600 && phase%13==0)begin
  selected_register=10'((phase/13)%24);read_register=1;
 end
 csb2bdma_req_pvld=write_register||read_register;
 csb2bdma_req_pd={7'b0,1'b1,write_register,register_value,12'b0,selected_register};
endtask


// Multiple independently launched groups, native external acknowledgements delayed.
// The peer returns only accepted read debt and completes only accepted write packets.
task prepare_ack_patterns(input integer index);
 integer phase,slot,step;
 prepare_stress(index);
 phase=index%16384;
 bdma2mcif_rd_req_ready=1;
 bdma2mcif_wr_req_ready=phase>=5000;
 mcif2bdma_wr_rsp_complete=stress_ack_debt>0 && phase>=10000 &&
                            ((phase<10200 && phase%17==0) || phase>=10200);
 write_register=0;read_register=0;selected_register=0;register_value=0;
 if(phase>=4 && phase<52 && (phase-4)%3==0) begin
  selected_register=10'((phase-4)/3);write_register=1;
  case(selected_register)
   0:register_value=32'h1000;
   2:register_value=32'h8000;
   5:register_value=3;
   7,8,10,11:register_value=32;
   15:register_value=1;
   default:register_value=0;
  endcase
 end else if(phase>=64 && phase<2944) begin
  slot=(phase-64)/90;step=(phase-64)%90;
  if(step==0)begin write_register=1;selected_register=12;register_value=1;end
  if(step==6)begin write_register=1;selected_register=10'(13+slot%2);register_value=1;end
 end else if(phase>=3000 && phase<3015 && (phase-3000)%3==0)begin
  // Publicly defined ignored writes to the five read-only status/counter words.
  write_register=1;selected_register=10'(16+(phase-3000)/3);register_value=32'hffffffff;
 end else if(phase>=3100 && phase%13==0)begin
  read_register=1;selected_register=10'((phase/13)%24);
 end
 csb2bdma_req_pvld=write_register||read_register;
 csb2bdma_req_pd={7'b0,1'b1,write_register,register_value,12'b0,selected_register};
endtask

endinterface
