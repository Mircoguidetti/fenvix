
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
generate for (genvar i = 0; i < 3; i++) begin : g logic [7:0] r; if (i == 0) always_ff @(posedge clk) r <= a; else always_ff @(posedge clk) r <= g[i-1].r; end endgenerate assign o = g[2].r; logic [23:0] z; always_ff @(posedge clk) z <= {z[15:0], a}; assign e = z[23:16];
endmodule
