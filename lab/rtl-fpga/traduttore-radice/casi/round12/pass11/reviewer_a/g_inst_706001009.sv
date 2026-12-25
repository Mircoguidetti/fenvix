module g_inst_706001009_u #(parameter int W = 8, parameter int K = 1)(input clk, input [W-1:0] a, b, input [3:0] c, output logic [W-1:0] y0, y1, y2);
 logic [W-1:0] m [4]; logic [7:0] n; logic [W-1:0] t; wire [3:0] k = 4'(K);
 always_ff @(posedge clk) begin m[c[1:0]] <= a; for (int i = 0; i < K; i++) if (c[3]) m[i % 4] <= m[(i + 1) % 4] + W'(i); n <= n + 8'(c) + 8'(K); end
 always_comb begin t = W'(c); t[K % W] = c[0]; end
 assign y0 = (~W'(((W'(K) + W'(m[0] - m[1])) ** c[1:0]) == W'($signed(({W{b[0]}} / W'(n))) >>> c)) >> K);
 always_ff @(posedge clk) case (c[1:0]) 0: y1 <= (($signed(a) < $signed(b) ? t : W'(a - b)) % (a - W'(k))); 1: y1 <= (W'($signed(c)) - a); 2: if (c[2]) y1 <= W'($signed(W'(c)) / $signed(W'(c))); else y1 <= (a | W'(a - b)); default: y1 <= (($signed(a) < $signed(b) ? a : W'(c[1])) ** 2); endcase
 assign y2 = (K > 3 ? ((W'(c) * b) + (W'(n) >> c[1:0])) : ((b ** K) | ({W{b[0]}} / W'(a < b))));
endmodule
module g_inst_706001009(input clk, input [69:0] x, z, input [3:0] c, output [31:0] o00, output [31:0] o01, output [31:0] o02, output [69:0] o10, output [69:0] o11, output [69:0] o12, output [63:0] o20, output [63:0] o21, output [63:0] o22);
 g_inst_706001009_u #(32, 0) i0(clk, x[31:0], 32'($signed(z[2:0])), c, o00, o01, o02);
 g_inst_706001009_u #(70, 8) i1(clk, z[69:0], z[69:0], 4'd5, o10, o11, o12);
 g_inst_706001009_u #(64, 5) i2(clk, 64'd1, z[63:0], c, o20, o21, o22);
endmodule
