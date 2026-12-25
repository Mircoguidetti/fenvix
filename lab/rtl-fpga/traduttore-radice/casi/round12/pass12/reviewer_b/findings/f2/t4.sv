module t4(input clk, input [7:0] a, b, input s, output [7:0] y, output reg [7:0] z, output [7:0] w);
 function [7:0] crc(input [7:0] p); integer j; begin crc = p; for (j=0;j<8;j=j+1) crc = {crc[6:0],1'b0} ^ (crc[7] ? 8'h1d : 8'h0); end endfunction
 reg [7:0] t; assign y = t; always @* begin case (a[1:0]) 0: t = crc(b); 1: t = a; 2: t = crc(a); default: t = 0; endcase end assign w = 0; always @(posedge clk) if (s) z <= crc(y);
endmodule
