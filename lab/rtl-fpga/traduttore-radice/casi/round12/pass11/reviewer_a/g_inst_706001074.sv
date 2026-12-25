module g_inst_706001074_u #(parameter int W = 8, parameter int K = 1)(input clk, input [W-1:0] a, b, input [3:0] c, output logic [W-1:0] y0, y1, y2);
 logic [W-1:0] m [4]; logic [7:0] n; logic [W-1:0] t; wire [3:0] k = 4'(K);
 always_ff @(posedge clk) begin m[c[1:0]] <= a ^ b; for (int i = 0; i < K; i++) if (c[3]) m[i % 4] <= m[(i + 1) % 4] + W'(i); n <= n + 8'(c) + 8'(K); end
 always_comb begin t = b; t[K % W] = c[0]; end
 always_ff @(posedge clk) y0 <= W'(K);
 assign y1 = (W'($signed(m[c[1:0]]) >>> c[1:0]) ** c[1:0]);
 always_comb case (c[1:0]) 0: y2 = (W'($signed(W'(a - b)) / $signed(W'(a - b))) ** 2); 1: y2 = (t ** c[1:0]); 2: if (c[2]) y2 = (-W'({W{b[0]}} < W'(c[1]))); else y2 = (t ** 2); default: y2 = (W'(a - b) * W'(a < b)); endcase
endmodule
module g_inst_706001074(input clk, input [69:0] x, z, input [3:0] c, output [3:0] o00, output [3:0] o01, output [3:0] o02, output [31:0] o10, output [31:0] o11, output [31:0] o12);
 g_inst_706001074_u #(4, 0) i0(clk, 4'd2, x[3:0], 4'd5, o00, o01, o02);
 g_inst_706001074_u #(32, 0) i1(clk, z[31:0], 32'd3, c, o10, o11, o12);
endmodule
