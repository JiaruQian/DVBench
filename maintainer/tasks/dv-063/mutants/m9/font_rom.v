`timescale 1ns / 1ps
// Module:      font_rom.v
// Description: Read-only bitmap font lookup table for 8x8 pixel characters.
//              Supports uppercase ASCII characters A-Z and space (codes 32-90).
//              Takes a 7-bit ASCII character code and 3-bit row index as inputs
//              and outputs an 8-bit bitmap row for use by text_overlay.v.
// Author:      5529114
// Date:        April 2026

module font_rom
(
    input  wire [6:0]  char_code,  // ASCII code (32-90)
    input  wire [2:0]  row,        // row within character (0-7)
    output reg  [7:0]  bitmap      // 8 pixel row bitmap
);

// Same font bits and four-state defaults, factored row selection.
function automatic [7:0] glyph_row;
    input [63:0] glyph;
    input [2:0] row_index;
    begin
        if (^row_index === 1'bx) glyph_row = 8'b0;
        else glyph_row = glyph[63 - 8*row_index -: 8];
    end
endfunction

always @(*) begin
    case(char_code)
        // Space
        7'd32: bitmap = glyph_row(64'b0000000000000000000000000000000000000000000000000000000000000000, row);
        // A
        7'd65: bitmap = glyph_row(64'b0011110001100110011001100111111001100110011001100110011000000000, row);
        // B
        7'd66: bitmap = glyph_row(64'b0111110001100110011001100111110001100110011001100111110000000000, row);
        // C
        7'd67: bitmap = glyph_row(64'b0011110001100110011000000110000001100000011001100011110000000000, row);
        // D
        7'd68: bitmap = glyph_row(64'b0111100001101100011001100110011001100110011011000111100000000000, row);
        // E
        7'd69: bitmap = glyph_row(64'b0111111001100000011000000111110001100000011000000111111000000000, row);
        // F
        7'd70: bitmap = glyph_row(64'b0111111001100000011000000111110001100000011000000110000000000000, row);
        // G
        7'd71: bitmap = glyph_row(64'b0011110001100110011000000110111001100110011001100011110000000000, row);
        // H
        7'd72: bitmap = glyph_row(64'b0110011001100110011001100111111001100110011001100110011000000000, row);
        // I
        7'd73: bitmap = glyph_row(64'b0011110000011000000110000001100000011000000110000011110000000000, row);
        // L
        7'd76: bitmap = glyph_row(64'b0110000001100000011000000110000001100000011000000111111000000000, row);
        // M
        7'd77: bitmap = glyph_row(64'b0100001001100110011111100101101001000010010000100100001000000000, row);
        // N
        7'd78: bitmap = glyph_row(64'b0110011001110110011111100110111001100110011001100110011000000000, row);
        // O
        7'd79: bitmap = glyph_row(64'b0011110001100110011001100110011001100110011001100011110000000000, row);
        // P
        7'd80: bitmap = glyph_row(64'b0111110001100110011001100111110001100000011000000110000000000000, row);
        // R
        7'd82: bitmap = glyph_row(64'b0111110001100110011001100111110001101100011001100110011000000000, row);
        // S
        7'd83: bitmap = glyph_row(64'b0011110001100110011000000011110000000110011001100011110000000000, row);
        // T
        7'd84: bitmap = glyph_row(64'b0111111000011000000110000001100000011000000110000001100000000000, row);
        // U
        7'd85: bitmap = glyph_row(64'b0110011001100110011001100110011001100110011001100011110000000000, row);
        // V
        7'd86: bitmap = glyph_row(64'b0110011001100110011001100110011001100110001111000001100000000000, row);
        // W
        7'd87: bitmap = glyph_row(64'b0100001001000010010000100101101001111110011001100100001000000000, row);
        // X (for split screen indicator)
        7'd88: bitmap = glyph_row(64'b0110011001100110001111000001100000111100011001100110011000000000, row);
        // Y
        7'd89: bitmap = glyph_row(64'b0110011001100110011001100011110000011000000110000001100000000000, row);
        default: bitmap = 8'b00000000;
    endcase
end

endmodule