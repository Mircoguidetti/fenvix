
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [15:0] p, q; always_ff @(posedge clk) if (rst) {p, q} <= a; else {p, q} <= {q, p}; assign y = {p, q};
endmodule
