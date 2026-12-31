
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] r; always_ff @(posedge clk) r <= a; assign y = r; initial if ($test$plusargs("x")) $finish;
endmodule
