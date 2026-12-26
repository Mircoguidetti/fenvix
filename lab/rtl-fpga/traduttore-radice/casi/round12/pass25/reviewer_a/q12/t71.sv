
module t71(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [7:0] l1; always_latch begin if (rst) l1 = 0; else if (c) l1 = a[7:0] + s; end logic [7:0] q; always_ff @(posedge clk) q <= l1; assign y = {q, l1}; assign e = {q, l1};
endmodule
