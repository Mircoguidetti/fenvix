
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] x; always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) begin logic [7:0] t; if (i == 0) t = a; else t = t + b; x = t; end o <= x; end logic [7:0] y; always_ff @(posedge clk) y <= a + 3 * b; assign e = y;
endmodule
