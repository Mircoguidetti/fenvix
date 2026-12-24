//C clk=2
module s_assume(input clk, input rst_n, input a, output reg q); m: assume property (@(posedge clk) $rose(a) |-> !$past(q)); always @(posedge clk) q <= a; endmodule
