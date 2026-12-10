`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Description: This module drives the seven segment displays. It // has got 8 different inputs
//						for the 8 digits on the board. // It's inputs are not directly the binary numbers.
//						 
//	a[0],b[0],c[0],d[0],e[0],f[0],g[0],p[0] belongs to digit0, rigth 
// most digit on the board.
//	a[1],b[1],c[1],d[1],e[1],f[1],g[1],p[1] belongs to digit1, 2.
// from the rigth most digit on the board.
//	a[2],b[2],c[2],d[2],e[2],f[2],g[2],p[2] belongs to digit2, 3. 
// from the rigth most digit on the board.
//	a[3],b[3],c[3],d[3],e[3],f[3],g[3],p[3] belongs to digit3, 3. 
// from the rigth most digit on the board.
//	a[4],b[4],c[4],d[4],e[4],f[4],g[4],p[4] belongs to digit4, 4. 
// from the rigth most digit on the board.
//	a[5],b[5],c[5],d[5],e[5],f[5],g[5],p[5] belongs to digit5, 5. 
// from the rigth most digit on the board.
//
//	a[6],b[6],c[6],d[6],e[6],f[6],g[6],p[6]belongs to digit6, 6. 
// from the rigth most digit on the board.
//
//	a[7],b[7],c[7],d[7],e[7],f[7],g[7],p[7] belongs to digit7, 
// left most digit on the board.
//						
// The values that you connect to these inputs will appear on the 
// display digits.
// Thus, you just need to make the appropriate connections.
//
//
//////////////////////////////////////////////////////////////////////////////////

module ssd(clk,reset,glyph,
		a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out,
		an
          );

input clk, reset;// set clock and reset as input(1 bit)
input [14:0] glyph;

output reg a_out,b_out,c_out,d_out,e_out,f_out,g_out,p_out;
output reg [7:0] an;

reg [3:0] state;//holds state number (3 bit)
reg [16:0] counter;//counter to slow the input clock

// always block: speed of the clock reduced by 100000
// times so that display works properly

always @ (posedge clk) begin //state counter

	if(reset) begin	//synchronus reset
		state <= 0; //if reset set state and counter to zero
		counter <= 0;
	end 

	else begin //else the counter untill 100000

		if(counter == 20'h186A0) begin	 //if equal to 100000
			if (state == 4'b1000) 
				state <= 1;
			else
				state <= state + 1;
			
			counter <= 0;
		end

		else
			counter <= counter + 1; //if not 100000 add 1
	end
end

//always block: gives the inputs to the leds by choosing 
//different display segment in each time

always@(posedge clk) // cycling through all ssd s at blocked clock pulses
begin
	if(reset)// if reset initilize the outputs
	begin
		an[7:0] <= 8'b11111111;
		a_out <= 1;
		b_out  <= 1;
		c_out  <= 1;
		d_out  <= 1;
		e_out  <= 1;
		f_out  <= 1;
		g_out  <= 1;
		p_out  <= 1;
	end
	else if(state == 4'b0001) 
//state 1 gives the led outputs to the AN0	
	begin
		an[7:0] <= 8'b11111110;
		a_out  <= glyph[0];
		b_out  <= 1'b0;
		c_out  <= glyph[3];
		d_out  <= glyph[5];
		e_out  <= glyph[8];
		f_out  <= glyph[10];
		g_out  <= glyph[13];
		p_out  <= 1'b1;
	end
	else if(state == 4'b0010) 
//state 2 gives the led outputs to the AN1		
	begin
		an[7:0] <= 8'b11111101;
		a_out  <= 1'b1;
		b_out  <= 1'b1;
		c_out  <= 1'b1;
		d_out  <= 1'b1;
		e_out  <= 1'b1;
		f_out  <= 1'b1;
		g_out  <= 1'b0;
		p_out  <= 1'b1;

	end
	else if(state == 4'b0011) 
//state 3 gives the led outputs to the AN2		
	begin
		an[7:0] <= 8'b11111011;
		a_out  <= 1'b1;
		b_out  <= 1'b1;
		c_out  <= 1'b1;
		d_out  <= 1'b0;
		e_out  <= 1'b0;
		f_out  <= 1'b0;
		g_out  <= 1'b1;
		p_out  <= 1'b1;

	end
	else if(state == 4'b0100)	
//state 4 gives the led outputs to the AN3	
	begin
		an[7:0] <= 8'b11110111;
		a_out  <= 1'b0;
		b_out  <= 1'b1;
		c_out  <= 1'b1;
		d_out  <= 1'b1;
		e_out  <= 1'b0;
		f_out  <= 1'b0;
		g_out  <= 1'b0;
		p_out  <= 1'b1;

	end
	else if(state == 4'b0101)	
//state 4 gives the led outputs to the AN4	
	begin
		an[7:0] <= 8'b11101111;
		a_out  <= glyph[1];
		b_out  <= glyph[2];
		c_out  <= glyph[4];
		d_out  <= glyph[6];
		e_out  <= 1'b0;
		f_out  <= glyph[11];
		g_out  <= 1'b0;
		p_out  <= 1'b1;

	end

	else if(state == 4'b0110)	
//state 4 gives the led outputs to the AN5	
	begin
		an[7:0] <= 8'b11011111;
		a_out  <= 1'b1;
		b_out  <= 1'b0;
		c_out  <= 1'b0;
		d_out  <= glyph[7];
		e_out  <= glyph[9];
		f_out  <= glyph[12];
		g_out  <= glyph[14];
		p_out  <= 1'b1;

	end

	else if(state == 4'b0111)	
//state 4 gives the led outputs to the AN6	
	begin
		an[7:0] <= 8'b10111111;
		a_out  <= 1'b1;
		b_out  <= 1'b1;
		c_out  <= 1'b1;
		d_out  <= 1'b1;
		e_out  <= 1'b1;
		f_out  <= 1'b1;
		g_out  <= 1'b0;
		p_out  <= 1'b1;

	end

	else if(state == 4'b1000)	
//state 4 gives the led outputs to the AN7	
	begin
		an[7:0] <= 8'b01111111;
		a_out  <= 1'b1;
		b_out  <= 1'b1;
		c_out  <= 1'b1;
		d_out  <= 1'b1;
		e_out  <= 1'b1;
		f_out  <= 1'b1;
		g_out  <= 1'b0;
		p_out  <= 1'b1;

	end

	else //For other states default inputs and outputs
	begin
		an[7:0] <= 8'b11111111;
		a_out  <= 1;
		b_out  <= 1;
		c_out  <= 1;
		d_out  <= 1;
		e_out  <= 1;
		f_out  <= 1;
		g_out  <= 1;
		p_out  <= 1;
	end
end

endmodule
