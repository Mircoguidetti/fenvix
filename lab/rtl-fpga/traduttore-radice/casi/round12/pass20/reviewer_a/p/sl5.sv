module automatic module_auto(input clk, input [7:0] a, input c, output logic [31:0] o); always_ff @(posedge clk) begin logic [7:0] t; t = 1; if (c) t = a; o <= t; end endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
module_auto i(clk, a, c, o); logic [7:0] y; always_ff @(posedge clk) y <= c ? a : 1; assign e = y;
endmodule
