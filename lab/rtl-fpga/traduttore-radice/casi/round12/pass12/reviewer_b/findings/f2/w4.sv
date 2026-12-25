module w4(input clk, input [7:0] a, b, input s, output [7:0] y, output logic [7:0] z, output [7:0] w);
 function [7:0] crc(input [7:0] p); integer j; begin crc = p; for (j=0;j<8;j=j+1) crc = {crc[6:0],1'b0} ^ (crc[7] ? 8'h1d : 8'h0); end endfunction
 reg [7:0] t, u; assign y = t; always @* if (s) t = crc(b); else if (a[1]) t = crc(a); assign w = crc(b)^crc(y); always @(posedge clk) z <= a;
endmodule
