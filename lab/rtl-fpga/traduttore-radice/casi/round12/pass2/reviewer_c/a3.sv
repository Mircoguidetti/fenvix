module a3(input clk, input [3:0] a,b, input c, output [7:0] y);
 reg [7:0] m [0:1];
 always @(posedge clk) m[0][3:0] = a;
 always @(posedge clk) begin m[0][7:4] = b; m[1] <= m[0]; end
 assign y = m[a[0]];
endmodule
