`timescale 1ns / 1ps

////////////////////////////////////////////////////////////////////////////////
// ECE369 - Computer Architecture
// Laboratory 3 (PostLab)
// Module - InstructionFetchUnit.v
// Description - Fetches the instruction from the instruction memory based on 
//               the program counter (PC) value.
// INPUTS:-
// Reset: 1-Bit input signal. 
// Clk: Input clock signal.
//
// OUTPUTS:-
// Instruction: 32-Bit output instruction from the instruction memory.
//
// FUNCTIONALITY:-
// Please connect up the following implemented modules to create this
// 'InstructionFetchUnit':-
//   (a) ProgramCounter.v
//   (b) PCAdder.v
//   (c) InstructionMemory.v
// Connect the modules together in a testbench so that the instruction memory
// outputs the contents of the next instruction indicated by the memory location
// in the PC at every clock cycle. Please initialize the instruction memory with
// some preliminary values for debugging purposes.
//
// @@ The 'Reset' input control signal is connected to the program counter (PC) 
// register which initializes the unit to output the first instruction in 
// instruction memory.
// @@ The 'Instruction' output port holds the output value from the instruction
// memory module.
// @@ The 'Clk' input signal is connected to the program counter (PC) register 
// which generates a continuous clock pulse into the module.
////////////////////////////////////////////////////////////////////////////////

module InstructionFetchUnit #(parameter PROGRAM_FILE = "code.txt") (Instruction, Reset, Clk,NewPC,Jump,PCNow,PCNext4,PCWrite);

	/* Please fill in the implementation here... */
	wire [31:0] PCAdderOut,PCNext,Instruction,PCOut;
	input Reset,Clk,Jump,PCWrite;
	input [31:0] NewPC;
	output [31:0] Instruction,PCNext4,PCNow;


	PCAdder adder(PCOut,PCAdderOut);
	ProgramCounter PC(PCNext,PCOut,Reset,Clk,PCWrite);
	InstructionMemory #(.PROGRAM_FILE(PROGRAM_FILE)) mem(PCOut,Instruction);
	mux_2to1_32bit JumpOrPCNext4Mux(PCNext,PCAdderOut,NewPC,Jump); 
	// mux_2to1_32bit JumpOrBranchMux(PCNext,PCNextBeforeBranch,ALUResult,Branch);
	// mux_2to1_32bit jumpsel(JumpIn, {PCOut[31:26],(JumpInstruction<<2)}, JumpRegister, JumpSel); 
	// ALU32Bit OffsetCalc(4'd2,PCOut,(InstructOffset<<2),ALUResult,Zero);

	assign PCNow = PCOut;
	assign PCNext4 = PCAdderOut;

endmodule


// Fixed no-branch instance: same three original NBA processes and full PC width.
module InstructionFetchUnit_fixed_live #(parameter PROGRAM_FILE="code.txt")
 (Instruction,Reset,Clk,PCWrite);
output [31:0] Instruction;
input Reset,Clk,PCWrite;
reg [31:0] PCOut,PCAdderOut,PCNext;
localparam [31:0] NewPC=32'b0;
localparam Jump=1'b0;
initial PCOut <= 32'h00000000;
always @(posedge Clk) begin
 if(Reset==1) PCOut <= 32'h00000000;
 else if(PCWrite==1) PCOut <= PCNext;
end
always @(PCOut) PCAdderOut <= PCOut + 32'h00000004;
always @(PCAdderOut,NewPC,Jump) begin
 if(Jump==0) PCNext <= PCAdderOut;
 else PCNext <= NewPC;
end
InstructionMemory #(.PROGRAM_FILE(PROGRAM_FILE)) mem(PCOut,Instruction);
endmodule
