
module x30(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
assert property (@(posedge clk) disable iff (rst) e |-> ##1 a != b); always_ff @(posedge clk) begin q <= a; assert (a < 200) else $error("x"); end assign r = 0;
endmodule
