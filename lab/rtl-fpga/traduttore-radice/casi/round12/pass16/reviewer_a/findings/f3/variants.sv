module t_v1(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always @* v = (a & b & ~a) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v2(input clk, input [15:0] a, b, input en, output logic [15:0] o); logic [15:0] v; initial v = 16'h1234; always @* v = a & ~a; always_ff @(posedge clk) o <= v + b; endmodule
module t_v3(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = (a | ~a) == 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v4(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = (a & 32'h0000ffff) == 32'h10000; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v5(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = {a, 1'b1} == {b, 1'b0}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v6(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = (a[3:0] + 16'd20) < 16'd4; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v7(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = a != 0 && a == 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v8(input clk, input [31:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb begin v = 0; if (|a) v = ~|a & |a; end always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_v9(input clk, input [15:0] a, b, output logic o, output o2); logic v; initial v = 1; always_comb v = |(a & ~a & b); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
