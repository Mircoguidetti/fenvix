
module cat_lhs (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic c; logic [7:0] h, l; always_ff @(posedge clk) {c, h, l} <= d + e; assign y = {h, l} ^ c;
endmodule
