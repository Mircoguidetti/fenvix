module g_inst_706001135_u #(parameter int W = 8, parameter int K = 1)(input clk, input [W-1:0] a, b, input [3:0] c, output logic [W-1:0] y0, y1, y2);
 logic [W-1:0] m [4]; logic [7:0] n; logic [W-1:0] t; wire [3:0] k = 4'(K);
 always_ff @(posedge clk) begin m[c[1:0]] <= a; for (int i = 0; i < K; i++) if (c[3]) m[i % 4] <= m[(i + 1) % 4] + W'(i); n <= n + 8'(c) + 8'(K); end
 always_comb begin t = W'(c); for (int i = 0; i < K; i++) t = (t << 1) ^ b; end
 always_ff @(posedge clk) case (c[1:0]) 0: y0 <= (~W'(t == W'(a - b)) >> c); 1: y0 <= (W'(c[1]) ** c[1:0]); 2: if (c[2]) y0 <= (W'($signed(c)) / W'(k)); else y0 <= (~W'(b == (W'(c[1]) * W'(a - b))) >> 1); default: y0 <= ((W'(c) << c[1:0]) >> c); endcase
 always_ff @(posedge clk) case (c[1:0]) 0: y1 <= (W'(a - b) * b); 1: y1 <= (-W'(t != W'(k))); 2: if (c[2]) y1 <= W'($signed(a) % $signed(W'(a - b))); else y1 <= W'($signed((W'($signed(c)) | W'(a < b))) / $signed((~W'({W{b[0]}} != W'(c)) >> 1))); default: y1 <= ((~W'(W'(c) != a) >> K) >> c[1:0]); endcase
 always_ff @(posedge clk) y2 <= (n == 0 ? (K > 3 ? (m[c[1:0]] ^ W'(K)) : (W'($signed(c)) >> c[1:0])) : ((W'(K) ** 2) * b));
endmodule
module g_inst_706001135(input clk, input [69:0] x, z, input [3:0] c, output [3:0] o00, output [3:0] o01, output [3:0] o02, output [69:0] o10, output [69:0] o11, output [69:0] o12, output [31:0] o20, output [31:0] o21, output [31:0] o22);
 g_inst_706001135_u #(4, 0) i0(clk, 4'($signed(z[2:0])), z[3:0], 4'd5, o00, o01, o02);
 g_inst_706001135_u #(70, 2) i1(clk, x[69:0], x[69:0], {2'd0, c[1:0]}, o10, o11, o12);
 g_inst_706001135_u #(32, 2) i2(clk, x[31:0], 32'd3, c, o20, o21, o22);
endmodule
