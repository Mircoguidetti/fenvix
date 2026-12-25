module w2(input clk, input [7:0] a, b, input s, output [7:0] y, output logic [7:0] z, output [7:0] w);
 function [7:0] crc(input [7:0] p); integer j; begin crc = 0; for (j=0;j<8;j=j+1) crc[j] = p[7-j]; end endfunction
 reg [7:0] t; assign y = t; always @* if (s) t = crc(b); assign w = crc(a); always @(posedge clk) z <= crc(a);
endmodule
