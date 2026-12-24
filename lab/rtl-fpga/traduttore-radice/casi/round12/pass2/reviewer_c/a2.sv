module a2(input clk, input [3:0] a,b, input c, output [7:0] y);
 reg [7:0] m [0:1];
 always @(posedge clk) m[c][3:0] = a;
 always @(posedge clk) m[c][7:4] = b;
 assign y = m[a[0]];
endmodule
