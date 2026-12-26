
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
always_comb begin logic [7:0] t; if (c) t = a; o = t; end logic [7:0] z; always_latch if (c) z = a; assign e = z;
endmodule
