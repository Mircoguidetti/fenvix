
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] r = 32'h55; always_ff @(posedge clk) if (en) r <= a; assign y = r;
endmodule
