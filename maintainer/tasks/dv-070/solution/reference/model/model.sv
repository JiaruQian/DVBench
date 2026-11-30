`timescale 1ns/1ps
module dvbench_model(input logic clk,input logic rst,input logic floor_0_p,input logic floor_1_p,input logic floor_2_p,input logic floor_3_p,input logic floor_4_p,input logic floor_0_d,input logic floor_1_d,input logic floor_2_d,input logic floor_3_d,input logic floor_4_d,input logic direction_1,input logic direction_2,input logic direction_3,output logic led_inside_4,output logic led_inside_3,output logic led_inside_2,output logic led_inside_1,output logic led_inside_0,output logic led_outside_4,output logic led_outside_3,output logic led_outside_2,output logic led_outside_1,output logic led_outside_0,output logic led_busy,output logic a_out,output logic b_out,output logic c_out,output logic d_out,output logic e_out,output logic f_out,output logic g_out,output logic p_out,output logic [7:0] an);
  // Input-history oracle: abstract request, travel and waiting records.
  // No DUT hierarchy, DUT modules or observed DUT output are referenced.
  typedef struct packed {
    logic [2:0] position, destination, insertion, remembered_request;
    logic [1:0] motion;
    logic request_allowed, never_requested;
    logic timer_running, timer_done, ascend_after_wait, descend_after_wait;
    logic [14:0] elapsed;
    logic [2:0] last_waiting, last_busy_stop;
    logic [4:0] lamps;
    logic busy;
  } elevator_history;
  elevator_history history;
  logic [24:0] source_count;
  logic service_clock;
  logic [4:0] sampled_buttons, delayed_buttons, previous_buttons, button_pulses;
  logic [19:0] scan_count;
  logic [3:0] scan_position;
  logic [8:0] previous_display_key;

  always @(posedge clk or negedge rst) begin
    if (!rst) begin source_count<=0; service_clock<=0; end
    else if (source_count==1000000) begin source_count<=0; service_clock<=~service_clock; end
    else source_count<=source_count+1'b1;
  end
  always @(posedge service_clock or negedge rst) begin
    if (!rst) begin sampled_buttons<=0;delayed_buttons<=0;previous_buttons<=0;button_pulses<=0;end
    else begin
      sampled_buttons<={floor_4_p,floor_3_p,floor_2_p,floor_1_p,floor_0_p};
      delayed_buttons<=sampled_buttons;
      previous_buttons<=delayed_buttons;
      button_pulses<=delayed_buttons & ~previous_buttons;
    end
  end
  function automatic logic admissible(input elevator_history h,input logic [2:0] requested,input logic upward);
    if(h.motion==1) admissible=(requested>h.position && requested<h.destination && upward==1);
    else if(h.motion==2) admissible=(requested<h.position && requested>h.destination && upward==0);
    else admissible=1;
  endfunction
  always @(posedge service_clock or negedge rst) begin : evolve_history
    elevator_history live, next_history;
    logic [4:0] offered;
    logic upward;
    integer chosen;
    live=history;next_history=history;
    if(!rst) begin
      // The request latch and last-busy-stop marker are intentionally unreset.
      next_history.position=0;next_history.destination=0;next_history.insertion=0;
      next_history.motion=0;next_history.lamps=0;next_history.busy=0;
      next_history.never_requested=1;next_history.timer_running=0;next_history.timer_done=1;
      next_history.elapsed=0;next_history.ascend_after_wait=0;next_history.descend_after_wait=0;
      next_history.last_waiting=7;
    end else begin
      offered=button_pulses | {floor_4_d,floor_3_d,floor_2_d,floor_1_d,floor_0_d};
      chosen=-1;upward=0;
      if(offered[1])begin chosen=1;upward=direction_1;end
      else if(offered[2])begin chosen=2;upward=direction_2;end
      else if(offered[3])begin chosen=3;upward=direction_3;end
      else if(offered[4])begin chosen=4;upward=0;end
      else if(offered[0])begin chosen=0;upward=1;end
      if(chosen>=0)begin
        live.remembered_request=3'(chosen);live.request_allowed=admissible(live,3'(chosen),upward);
        next_history.remembered_request=live.remembered_request;next_history.request_allowed=live.request_allowed;
      end
      if(live.request_allowed && live.remembered_request!=live.last_waiting)begin
        live.never_requested=0;next_history.never_requested=0;
        if(live.position!=live.remembered_request && live.remembered_request<=4)
          next_history.lamps[live.remembered_request]=1;
        if(live.motion==0 && live.busy!=1)begin
          live.destination=live.remembered_request;next_history.destination=live.destination;
          if(live.destination>live.position)live.motion=1;
          else if(live.destination<live.position)live.motion=2;
          else live.motion=0;
          next_history.motion=live.motion;
        end else if((live.motion==1 || live.motion==2) && live.busy!=1)
          begin live.insertion=live.remembered_request;next_history.insertion=live.insertion;end
      end
      if(live.position==live.destination)begin
        next_history.insertion=live.position;
        if(live.position<=4)next_history.lamps[live.position]=0;
        if(~live.never_requested && live.last_busy_stop!=live.position)next_history.timer_running=1;
        else if(live.timer_done)next_history.motion=0;
      end else if(live.position==live.insertion)begin
        next_history.remembered_request=live.destination;
        if(live.position<=4)next_history.lamps[live.position]=0;
        if(~live.never_requested && live.last_busy_stop!=live.position && live.motion)next_history.timer_running=1;
        else if(live.timer_done)begin
          if(live.motion==1)begin next_history.ascend_after_wait=1;next_history.timer_running=1;end
          else if(live.motion==2)begin next_history.descend_after_wait=1;next_history.timer_running=1;end
        end
      end else if(live.last_waiting!=live.position)begin
        next_history.timer_running=1;next_history.last_waiting=live.position;
      end else if(live.motion==1 && live.timer_running!=1 && live.busy!=1 && (live.position!=live.destination || live.position!=live.insertion))
        next_history.position=live.position+3'd1;
      else if(live.motion==2 && live.timer_running!=1 && live.busy!=1 && (live.position!=live.destination || live.position!=live.insertion))
        next_history.position=live.position-3'd1;
      if(live.timer_running)begin
        if(live.elapsed>=250)begin
          next_history.timer_done=1;next_history.elapsed=0;next_history.timer_running=0;next_history.last_waiting=live.position;
          if(live.descend_after_wait)begin next_history.descend_after_wait=0;next_history.position=live.position-3'd1;end
          else if(live.ascend_after_wait)begin next_history.ascend_after_wait=0;next_history.position=live.position+3'd1;end
        end else begin next_history.timer_done=0;next_history.elapsed=live.elapsed+15'd1;next_history.timer_running=1;end
      end
      if((live.position==live.destination || live.position==live.insertion) && live.timer_running && ~live.timer_done)begin
        next_history.busy=1;next_history.last_busy_stop=live.position;next_history.last_waiting=live.position;
      end else if(live.timer_done || (live.position!=live.insertion && live.position!=live.destination))next_history.busy=0;
    end
    history<=next_history;
  end
  always_comb begin
    {led_inside_4,led_inside_3,led_inside_2,led_inside_1,led_inside_0}=history.lamps;
    {led_outside_4,led_outside_3,led_outside_2,led_outside_1,led_outside_0}=history.lamps;
    led_busy=history.busy;
  end
  function automatic logic [7:0] display_code(input logic[3:0] digit,input elevator_history h);
    case(digit)
      1:case(h.position)
        1:display_code=8'b10011111;
        2:display_code=8'b00100101;
        3:display_code=8'b00001101;
        4:display_code=8'b10011001;
        default:display_code=8'b00000011;
      endcase
      2,7,8:display_code=8'b11111101;
      3:display_code=8'b11100011;
      4:display_code=8'b01110001;
      5:display_code=h.motion==1 ? 8'b00110001 : h.motion==2 ? 8'b11000101 : 8'b10000101;
      6:display_code=h.motion==1 ? 8'b10000011 : h.motion==2 ? 8'b10000101 : 8'b10011111;
      default:display_code=8'hff;
    endcase
  endfunction
  always @(posedge clk)begin
    if(!rst)begin
      scan_count<=0;scan_position<=0;an<=8'hff;previous_display_key<=9'bx;
      {a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out}<=8'hff;
    end else begin
      if(scan_count==100000)begin scan_count<=0;scan_position<=scan_position==8 ? 1 : scan_position+1'b1;end
      else scan_count<=scan_count+1'b1;
      if(previous_display_key !== {scan_position,history.position,history.motion})begin
        previous_display_key<={scan_position,history.position,history.motion};
        an<=(scan_position>=1 && scan_position<=8) ? ~(8'b1<<(scan_position-1)) : 8'hff;
        {a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out}<=display_code(scan_position,history);
      end
    end
  end
endmodule
