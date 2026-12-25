module w6(input clk, input [7:0] a, b, input s, output [7:0] y, output logic [7:0] z, output [7:0] w);
 function [7:0] crc(input [7:0] p); integer j; begin crc = 0; for (j=0;j<8;j=j+1) crc[j] = p[7-j]; end endfunction
 reg [7:0] t, u; assign y = t; always @* if (s) t = a; else if (a[0]) t = (crc(a)!=b) ? a : b; assign w = crc(b); assign z = crc(y);
endmodule
