
module cat_lhs_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [7:0] m [2]; always_ff @(posedge clk) {m[0], m[1]} <= d; assign y = {m[1], m[0]};
endmodule
