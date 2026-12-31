
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] p, n; always_ff @(posedge clk) p <= a; always_ff @(negedge clk) n <= p; assign y = clk ? p : n;
endmodule
