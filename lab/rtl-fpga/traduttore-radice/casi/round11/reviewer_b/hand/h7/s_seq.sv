//C clk=2
module s_seq(input clk, input rst_n, input a, input b, input c, output reg q); sequence s1; a ##[1:3] b; endsequence property p1; @(posedge clk) disable iff (!rst_n) s1 |-> ##2 c; endproperty assert property (p1); always @(posedge clk) q <= a; endmodule
