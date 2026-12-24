module i07_eq_x(input clk, input [3:0] a, output reg [2:0] q); always @(posedge clk) begin q[0] <= (a == 4'b1xx0); q[1] <= (a != 4'b1xx0); if (a == 4'bx) q[2] <= 1; else q[2] <= 0; end endmodule
