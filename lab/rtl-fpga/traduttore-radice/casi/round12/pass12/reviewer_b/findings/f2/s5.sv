module s5(input clk, input [7:0] a, b, input s, output [7:0] y, output reg [7:0] z, output [7:0] w);
 function [7:0] rev(input [7:0] p); integer j; begin rev = 0; for (j=0;j<8;j=j+1) if (p[j]) rev = rev ^ (8'h1d << (j & 3)); end endfunction
 reg [7:0] t; assign y = t; always @* begin t = a; if (s) t = rev(b); end assign w = 0; always @(posedge clk) if (s) z <= rev(a);
endmodule
