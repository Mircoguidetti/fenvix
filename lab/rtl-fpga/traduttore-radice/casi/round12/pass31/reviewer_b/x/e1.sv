// default port through two levels, connected to a register with an initial value, read by a latch and by a list
module in2(input clk, input logic e = 1'b1, input logic [3:0] d = 4'h6, output logic [3:0] q, output logic [3:0] c); always_latch if(e) q = d; always @(e) c = d; endmodule
module in1(input clk, input logic e = 1'b0, input logic [3:0] d = 4'h9, output [3:0] q, c, q2, c2); in2 a(.clk,.e(e),.d(d),.q(q),.c(c)); in2 b(.clk,.d(d),.q(q2),.c(c2)); endmodule
module e1(input clk, input [3:0] x, output [3:0] q,c,q2,c2,q3,c3,q4,c4); logic z = 1'b1; logic [3:0] r = 4'h2; always_ff @(posedge clk) begin z<=x[0]; r<=r+x; end in1 u(.clk,.e(z),.d(r),.q,.c,.q2,.c2); in1 v(.clk,.q(q3),.c(c3),.q2(q4),.c2(c4)); endmodule
