module k10(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 wire rn = rst_n & ~(q[3:0] == 9); always_ff @(posedge clk or negedge rn) if (!rn) q <= 0; else q <= q + 1; assign o = {15'b0, rn};
endmodule
