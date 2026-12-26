module u #(parameter N = 2)(input clk, input [7:0] x, output [31:0] y); generate if (N == 0) assign y = x; else begin logic [7:0] r; always_ff @(posedge clk) r <= x; u #(.N(N - 1)) n(clk, r, y); end endgenerate endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.N(3)) i(clk, a, o); logic [23:0] z; always_ff @(posedge clk) z <= {z[15:0], a}; assign e = z[23:16];
endmodule
