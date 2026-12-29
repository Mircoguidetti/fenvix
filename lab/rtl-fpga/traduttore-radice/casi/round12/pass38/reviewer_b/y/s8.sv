
module s8(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] ld; always_ff @(posedge clk or posedge rst) if (rst) q <= a; else q <= q + 1; assign r = 32'(x) * y == 32'h9c41;
endmodule
