module e09_crc(input clk, input rst, input en, input [7:0] d, output reg [15:0] crc); function [15:0] nx(input [7:0] d, input [15:0] c); reg fb; begin fb = d[7] ^ c[15]; nx = {c[14:12], c[11] ^ fb, c[10:5], c[4] ^ fb, c[3:0], fb}; end endfunction always @(posedge clk) if (rst) crc <= 16'hFFFF; else if (en) crc <= nx(d, crc);
endmodule
