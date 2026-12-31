
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] q [4]; always_ff @(posedge clk) q <= '{q[1], q[2], q[3], a}; assign y = q[i[1:0]];
endmodule
