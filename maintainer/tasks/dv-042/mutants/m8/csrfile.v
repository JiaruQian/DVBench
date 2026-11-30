/*
 * Copyright (c) 2023-2024 C*Core Technology Co.,Ltd,Suzhou.
 * Ventus-RTL is licensed under Mulan PSL v2.
 * You can use this software according to the terms and conditions of the Mulan PSL v2.
 * You may obtain a copy of Mulan PSL v2 at:
 *          http://license.coscl.org.cn/MulanPSL2
 * THIS SOFTWARE IS PROVIDED ON AN "AS IS" BASIS, WITHOUT WARRANTIES OF ANY KIND,
 * EITHER EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO NON-INFRINGEMENT,
 * MERCHANTABILITY OR FIT FOR A PARTICULAR PURPOSE.
 * See the Mulan PSL v2 for more details. */
// Author: Gu, Zihan
// Description:
`timescale 1ns/1ns
//`include "IDecode_define.v"
`include "define.v"

module  csrfile(
  input                           clk                             ,
  input                           rst_n                           ,

  //control signal
  input   [31:0]                  ctrl_inst_i                     ,
  input   [1:0]                   ctrl_csr_i                      ,
  input                           ctrl_custom_signal_0_i          ,
  input                           ctrl_isvec_i                    ,

  input   [`XLEN-1:0]             in1_i                           ,
  input                           write_i                         ,

  //CTA2csr
  input                           CTA2csr_valid_i                 ,
  input   [`WF_COUNT_WIDTH-1:0]   dispatch2cu_wg_wf_count_i       ,
  input   [`WAVE_ITEM_WIDTH-1:0]  dispatch2cu_wf_size_dispatch_i  ,
  input   [`SGPR_ID_WIDTH:0]      dispatch2cu_sgpr_base_dispatch_i,
  input   [`VGPR_ID_WIDTH:0]      dispatch2cu_vgpr_base_dispatch_i,
  input   [`TAG_WIDTH-1:0]        dispatch2cu_wf_tag_dispatch_i   ,
  input   [`LDS_ID_WIDTH:0]       dispatch2cu_lds_base_dispatch_i ,
  //input   [`MEM_ADDR_WIDTH-1:0]   dispatch2cu_start_pc_dispatch_i ,
  input   [`MEM_ADDR_WIDTH-1:0]   dispatch2cu_pds_base_dispatch_i ,
  //input   [`MEM_ADDR_WIDTH-1:0]   dispatch2cu_gds_base_dispatch_i ,
  input   [`MEM_ADDR_WIDTH-1:0]   dispatch2cu_csr_knl_dispatch_i  ,
  input   [`WG_SIZE_X_WIDTH-1:0]  dispatch2cu_wgid_x_dispatch_i   ,
  input   [`WG_SIZE_Y_WIDTH-1:0]  dispatch2cu_wgid_y_dispatch_i   ,
  input   [`WG_SIZE_Z_WIDTH-1:0]  dispatch2cu_wgid_z_dispatch_i   ,
  input   [31:0]                  dispatch2cu_wg_id_i             ,
  //input   [`DEPTH_WARP-1:0]       wid_i                           ,

  output  [`XLEN-1:0]             wb_wxd_rd_o                     ,
  output  [2:0]                   frm_o                           ,
  output  [`SGPR_ID_WIDTH:0]      sgpr_base_o                     ,
  output  [`VGPR_ID_WIDTH:0]      vgpr_base_o                     ,
  output  [`XLEN-1:0]             simt_rpc_o                      ,
  output  [`XLEN-1:0]             lsu_tid_o                       ,
  output  [`XLEN-1:0]             lsu_pds_o                       ,
  output  [`XLEN-1:0]             lsu_numw_o                      
  );
  // Machine Trap-Vector Base-Address Register ({mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0]})
  reg [0:0] mtvec_packed;
  // Machine Interrupt Registers ({mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[3],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[1],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[0],mip_packed[4],mip_packed[2],mip_packed[2]} and {mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[3],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[1],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[0],mie_packed[4],mie_packed[2],mie_packed[2]})
  reg             mtip;// timer interrupt-pending bits
  reg             stip;

  reg             mtie;// timer interrupt-enable bits
  reg             stie;

  reg             msip;// software interrupt-pending bits

  reg             msie;// software interrupt-enable bits

  reg             meip;// external interrupt-pending bits

  reg             meie;// external interrupt-enable bits

  reg [4:0] mip_packed;
  reg [4:0] mie_packed;

  
  reg             mie_bit;// interrupt-enable bit
  reg             sie;

  reg             mpie;// to support nested tarps

  reg             mpp;


  reg [4:0] mstatus_packed;

  // Machine Scratch Register (mscratch)
  reg [`XLEN-1:0] mscratch;

  // Machine Exception Program Counter (mepc)
  reg [`XLEN-1:0] mepc;

  // Machine Cause Register (mcause)
  reg [`XLEN-1:0] mcause;

  // Machine Trap Value Register (mtval)
  reg [`XLEN-1:0] mtval;

  // thread message register
  reg [3:0] threadid_compact;
  reg [`WF_COUNT_WIDTH-1:0]   wg_wf_count;
  reg [`WAVE_ITEM_WIDTH-1:0]  wf_size_dispatch;
  reg [`MEM_ADDR_WIDTH-1:0]   knl_base;
  reg [31:0]                  wg_id;
  reg [3:0] wf_tag_dispatch_compact;
  reg [19:0] lds_base_dispatch_compact;
  reg [`MEM_ADDR_WIDTH-1:0]   pds_baseaddr;
  reg [`WG_SIZE_X_WIDTH-1:0]  wg_id_x;
  reg [`WG_SIZE_Y_WIDTH-1:0]  wg_id_y;
  reg [`WG_SIZE_Z_WIDTH-1:0]  wg_id_z;
  reg [31:0]                  csr_print;
  reg [31:0]                  rpc;
  reg [`SGPR_ID_WIDTH:0]      sgpr_base_dispatch;
  reg [`VGPR_ID_WIDTH:0]      vgpr_base_dispatch;
  wire [31:0]                 lds_base_dispatch_h;

  // float csr address
  reg             nv;
  reg             dz;
  reg             of;
  reg             uf;
  reg             nx;
  reg [4:0]       fflags;
  reg [2:0]       frm;
  reg [8:0] fcsr_packed;

  // Vector csr address
  reg                         vill;

  reg [2:0]                   vsew;//only support e32

  reg [1:0] vlmax_packed;
  //reg [`XLEN-1:0]             vstart;
  //reg                         vxsat;//fix-point accrued saturation flag
  //reg [1:0]                   vxrm;//fix point rounding mode
  //reg [`XLEN-1:0]             vcsr;
  //reg [`XLEN-1:0]             vl;
  reg [4:0] vtype_packed;
  //reg [`XLEN-1:0]             vlenb;

  wire  [11:0]                csr_addr;
  wire  [`XLEN-1:0]           csr_input;
  wire                        wen;
  wire  [`XLEN-1:0]           wdata;
  reg   [`XLEN-1:0]           csr_rdata;
  reg   [`XLEN-1:0]           csr_wdata;

  assign csr_addr = ctrl_inst_i[31:20];
  assign csr_input = in1_i;
  assign wdata = (wen & ctrl_custom_signal_0_i) ? csr_input : 
                 ((wen & ctrl_isvec_i) ? ((csr_input < {vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[0],vlmax_packed[1],vlmax_packed[1]}) ? csr_input : {vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[1],vlmax_packed[0],vlmax_packed[1],vlmax_packed[1]}) : csr_rdata);
  assign wen = (|ctrl_csr_i) & write_i;
  assign lds_base_dispatch_h = 32'h70000000;
  
  always@(*) begin
    case(ctrl_csr_i)
      2'b01   : csr_wdata = csr_input;
      2'b10   : csr_wdata = csr_rdata | csr_input;
      2'b11   : csr_wdata = csr_rdata & (~csr_input);
      default : csr_wdata = 'd0;
    endcase
  end

  always@(*) begin
    case(csr_addr)
      `CSR_MSTATUS            : csr_rdata = {mstatus_packed[4],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[2],mstatus_packed[2],mstatus_packed[3],mstatus_packed[3],mstatus_packed[4],mstatus_packed[1],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4],mstatus_packed[0],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4]};
      `CSR_MIE                : csr_rdata = {mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[3],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[1],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[0],mie_packed[4],mie_packed[2],mie_packed[2]};
      `CSR_MTVEC              : csr_rdata = {mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0],mtvec_packed[0]};
      `CSR_MSCRATCH           : csr_rdata = mscratch;
      `CSR_MEPC               : csr_rdata = mepc;
      `CSR_MCAUSE             : csr_rdata = mcause;
      `CSR_MTVAL              : csr_rdata = mtval;
      `CSR_MIP                : csr_rdata = {mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[3],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[1],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[0],mip_packed[4],mip_packed[2],mip_packed[2]};
      `CSR_FRM                : csr_rdata = frm;
      `CSR_FCSR               : csr_rdata = {fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[8],fcsr_packed[7],fcsr_packed[6],fcsr_packed[5],fcsr_packed[4],fcsr_packed[3],fcsr_packed[2],fcsr_packed[1],fcsr_packed[0]};
      `CSR_FFLAGS             : csr_rdata = fflags;
      `CSR_VTYPE              : csr_rdata = {vtype_packed[4],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[3],vtype_packed[4],vtype_packed[4],vtype_packed[2],vtype_packed[1],vtype_packed[0],vtype_packed[4],vtype_packed[4],vtype_packed[4]};
      `CSR_THREADID           : csr_rdata = {threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[3],threadid_compact[2],threadid_compact[1],threadid_compact[0],threadid_compact[3],threadid_compact[3]};
      `CSR_WG_WF_COUNT        : csr_rdata = wg_wf_count;
      `CSR_WF_SIZE_DISPATCH   : csr_rdata = wf_size_dispatch;
      `CSR_KNL_BASE           : csr_rdata = knl_base;
      `CSR_WG_ID              : csr_rdata = wg_id;
      `CSR_WF_TAG_DISPATCH    : csr_rdata = {wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[2],wf_tag_dispatch_compact[1],wf_tag_dispatch_compact[0]};
      `CSR_LDS_BASE_DISPATCH  : csr_rdata = {lds_base_dispatch_compact[19],lds_base_dispatch_compact[18],lds_base_dispatch_compact[18],lds_base_dispatch_compact[18],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[19],lds_base_dispatch_compact[17],lds_base_dispatch_compact[16],lds_base_dispatch_compact[15],lds_base_dispatch_compact[14],lds_base_dispatch_compact[13],lds_base_dispatch_compact[12],lds_base_dispatch_compact[11],lds_base_dispatch_compact[10],lds_base_dispatch_compact[9],lds_base_dispatch_compact[8],lds_base_dispatch_compact[7],lds_base_dispatch_compact[6],lds_base_dispatch_compact[5],lds_base_dispatch_compact[4],lds_base_dispatch_compact[3],lds_base_dispatch_compact[2],lds_base_dispatch_compact[1],lds_base_dispatch_compact[0]};
      `CSR_PDS_BASEADDR       : csr_rdata = pds_baseaddr;
      `CSR_WG_ID_X            : csr_rdata = wg_id_x;
      `CSR_WG_ID_Y            : csr_rdata = wg_id_y;
      `CSR_WG_ID_Z            : csr_rdata = wg_id_z;
      `CSR_RPC                : csr_rdata = csr_print;
      `CSR_RPC                : csr_rdata = rpc;
      default                 : csr_rdata = 'd0;
    endcase
  end

  //output
  assign wb_wxd_rd_o  = wdata;
  assign simt_rpc_o   = rpc;
  assign sgpr_base_o  = sgpr_base_dispatch;
  assign vgpr_base_o  = vgpr_base_dispatch;
  assign frm_o        = frm;
  assign lsu_tid_o    = {wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[3],wf_tag_dispatch_compact[2],wf_tag_dispatch_compact[1],wf_tag_dispatch_compact[0]} * `NUM_THREAD;
  assign lsu_pds_o    = pds_baseaddr;
  assign lsu_numw_o   = wg_wf_count;

  //rpc,csr_print
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      rpc       <= 'd0;
      csr_print <= 'd0;
    end
    else if(wen & ctrl_custom_signal_0_i) begin
      rpc       <= csr_input;
    end
    else if(wen & csr_addr == `CSR_PRINT) begin
      csr_print <= csr_wdata;
    end
    else begin
      rpc       <= rpc;
      csr_print <= csr_print;
    end
  end
  
  //{mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[4],mie_packed[3],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[1],mie_packed[4],mie_packed[2],mie_packed[2],mie_packed[0],mie_packed[4],mie_packed[2],mie_packed[2]} and {mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[4],mip_packed[3],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[1],mip_packed[4],mip_packed[2],mip_packed[2],mip_packed[0],mip_packed[4],mip_packed[2],mip_packed[2]} 
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      mtip <= 'd0;
      stip <= 'd0;

      mtie <= 'd0;
      stie <= 'd0;

      msip <= 'd0;

      msie <= 'd0;

      meip <= 'd0;

      meie <= 'd0;

    end
    else if(wen & csr_addr == `CSR_MIP) begin
      mtip <= csr_wdata[7];
      stip <= 'd0;

      msip <= csr_wdata[3];

      meip <= csr_wdata[11];

    end
    else if(wen & csr_addr == `CSR_MIE) begin
      mtie <= csr_wdata[7];
      stie <= 'd0;

      msie <= csr_wdata[3];

      meie <= csr_wdata[11];

    end
    else begin
      mtip <= mtip;
      stip <= stip;

      mtie <= mtie;
      stie <= stie;

      msip <= msip;

      msie <= msie;

      meip <= meip;

      meie <= meie;

    end
  end

  always @(*) begin
      mip_packed = {1'b0,meip,stip,mtip,msip};
      mie_packed = {1'b0,meie,stie,mtie,msie};
  end

  //{mstatus_packed[4],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[4],mstatus_packed[2],mstatus_packed[2],mstatus_packed[3],mstatus_packed[3],mstatus_packed[4],mstatus_packed[1],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4],mstatus_packed[0],mstatus_packed[3],mstatus_packed[4],mstatus_packed[4]}
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      mie_bit  <= 'd0;
      sie  <= 'd0;

      mpie <= 'd0;

      mpp  <= 'd0;


    end
    else if(wen & csr_addr == `CSR_MSTATUS) begin
      mie_bit <= csr_wdata[3];
      mpie    <= csr_wdata[7];
      mpp     <= 2'd3;
    end
    else begin
      mie_bit  <= mie_bit;
      sie  <= sie;

      mpie <= mpie;

      mpp  <= 2'd3;


    end
  end

  always @(*) begin
    mstatus_packed = {sie,1'b0,mpp,mpie,mie_bit};
  end

  //mscratch,mepc,mcause,mtval
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      mscratch <= 'd0;
      mepc     <= 'd0;
      mcause   <= 'd0;
      mtval    <= 'd0;
      mtvec_packed <= {1'b0};
    end
    else if(wen & csr_addr == `CSR_MSCRATCH) begin
      mscratch <= csr_wdata;
    end
    else if(wen & csr_addr == `CSR_MEPC) begin
      mepc     <= csr_wdata;
    end
    else if(wen & csr_addr == `CSR_MCAUSE) begin
      mcause   <= csr_wdata;
    end
    else if(wen & csr_addr == `CSR_MTVAL) begin
      mtval    <= csr_wdata;
    end
    else begin
      mscratch <= mscratch;
      mepc     <= mepc;
      mcause   <= mcause;
      mtval    <= mtval;
      mtvec_packed <= {1'b0};
    end
  end

  //thread message register
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      threadid_compact <= 'd0;   
      wg_wf_count        <= 'd0;
      wf_size_dispatch   <= 'd0;
      knl_base           <= 'd0;
      wg_id              <= 'd0;
      wf_tag_dispatch_compact <= 'd0;
      lds_base_dispatch_compact <= 'd0;
      pds_baseaddr       <= 'd0;
      wg_id_x            <= 'd0;
      wg_id_y            <= 'd0;
      wg_id_z            <= 'd0;
      sgpr_base_dispatch <= 'd0;
      vgpr_base_dispatch <= 'd0;
    end
    else if(CTA2csr_valid_i) begin
      threadid_compact <= {1'b0,dispatch2cu_wf_tag_dispatch_i[2:0]};
      wg_wf_count        <= dispatch2cu_wg_wf_count_i;
      wf_size_dispatch   <= dispatch2cu_wf_size_dispatch_i;
      knl_base           <= dispatch2cu_csr_knl_dispatch_i;
      wg_id              <= dispatch2cu_wg_id_i;
      wf_tag_dispatch_compact <= {1'b0,dispatch2cu_wf_tag_dispatch_i[2:0]};
      lds_base_dispatch_compact <= {1'b0,1'b1,dispatch2cu_lds_base_dispatch_i};
      pds_baseaddr       <= dispatch2cu_pds_base_dispatch_i;
      wg_id_x            <= dispatch2cu_wgid_x_dispatch_i;
      wg_id_y            <= dispatch2cu_wgid_y_dispatch_i;
      wg_id_z            <= dispatch2cu_wgid_z_dispatch_i;
      sgpr_base_dispatch <= dispatch2cu_sgpr_base_dispatch_i;
      vgpr_base_dispatch <= dispatch2cu_vgpr_base_dispatch_i;
    end
    else begin
      threadid_compact <= threadid_compact;   
      wg_wf_count        <= wg_wf_count;
      wf_size_dispatch   <= wf_size_dispatch;
      knl_base           <= knl_base;
      wg_id              <= wg_id;
      wf_tag_dispatch_compact <= wf_tag_dispatch_compact;
      lds_base_dispatch_compact <= lds_base_dispatch_compact;
      pds_baseaddr       <= pds_baseaddr;
      wg_id_x            <= wg_id_x;
      wg_id_y            <= wg_id_y;
      wg_id_z            <= wg_id_z;
      sgpr_base_dispatch <= sgpr_base_dispatch;
      vgpr_base_dispatch <= vgpr_base_dispatch;
    end
  end

  //float csr address
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      nv  <= 'd0;
      dz  <= 'd0;
      of  <= 'd0;
      uf  <= 'd0;
      nx  <= 'd0;
      frm <= 'd0;
    end
    else if(wen & csr_addr == `CSR_FFLAGS) begin
      nv  <= csr_wdata[4];
      dz  <= csr_wdata[3];
      of  <= csr_wdata[2];
      uf  <= csr_wdata[1];
      nx  <= csr_wdata[0];
    end
    else if(wen & csr_addr == `CSR_FRM) begin
      frm <= csr_wdata[2:0];
    end
    else begin
      nv  <= nv;
      dz  <= dz;
      of  <= of;
      uf  <= uf;
      nx  <= nx;
      frm <= frm;
    end
  end

  always @(*) begin
    fflags = {nv,dz,of,uf,nx};
    fcsr_packed = {1'b0,frm[2],frm[1],frm[0],fflags[4],fflags[3],fflags[2],fflags[1],fflags[0]};
  end

  //Vector csr address
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      vill   <= 'd0;

      vsew   <= 'd0;

      vlmax_packed <= {1'b0,1'b0};
      //vstart <= 'd0;
      //vxsat  <= 'd0;
      //vxrm   <= 'd0;
      //vcsr   <= 'd0;
      //vl     <= 'd0;
      //vlenb  <= 'd0;
    end
    else begin
      vill   <= 'd0;

      vsew   <= 3'd2;

      vlmax_packed <= {1'b0,1'b1};
      //vstart <= 'd0;
      //vxsat  <= 'd0;
      //vxrm   <= 'd0;
      //vcsr   <= 'd0;
      //vl     <= 'd0;
      //vlenb  <= 'd0;
    end
  end

  always @(*) begin
    vtype_packed = {vill,1'b0,vsew[2],vsew[1],vsew[0]};
  end

endmodule

  
  
      
  

