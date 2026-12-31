
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_ff @(posedge clk) y <= a; assert property (@(posedge clk) disable iff (rst) en |-> ##1 y == $past(a)); a1: assert final (1);
endmodule
