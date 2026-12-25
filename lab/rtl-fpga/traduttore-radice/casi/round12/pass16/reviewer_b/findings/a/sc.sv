module t_k1(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] n; always @* n <= a + y; always @(n) y = y ^ n; endmodule
module t_k2(input clk, rst, input [3:0] a, output logic [3:0] y); logic r2; always_ff @(posedge clk) r2 <= rst; wire ar = r2 | rst; always_ff @(posedge clk or posedge ar) if (ar) y <= 1; else y <= y + a; endmodule
module t_k3(input clk, input [3:0] a, output logic [3:0] y, output logic v); logic [3:0] c; always_ff @(posedge clk) begin c <= c + 1; v <= 0; if (c == a) begin v <= 1; c <= 0; end end always_ff @(posedge v) y <= y + c; endmodule
module t_k4(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c = 4'd9; wire [3:0] w = c + 1; logic t; assign t = w[0]; always_ff @(posedge t) y <= y + 1; always_ff @(posedge clk) c <= a; endmodule
module t_k5(input clk, input [3:0] a, output logic [3:0] y); logic en = 1; always_latch if (en) y = a; always_ff @(posedge clk) en <= a[0]; endmodule
module t_k6(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] c = 0; always_ff @(posedge clk) c <= c + 1; always @(c) case (c) 1: y = a; 2: y = a + 1; default: y = y; endcase endmodule
module t_k7(input clk, input [3:0] a, output logic [3:0] y, z); logic [3:0] q; always @(posedge clk) begin q = a; y <= q; end always @(negedge clk) z <= q; endmodule
module t_k8(input clk, input [1:0] a, output logic [3:0] y); logic [3:0] m; initial m = 4'b0110; assign y = {4{m[a]}}; endmodule
module t_k9(input clk, input [3:0] a, output logic [3:0] y); parameter E = 0; logic [3:0] q = 3; generate if (E) always_ff @(posedge clk) q <= a; endgenerate assign y = q ^ a; endmodule
module t_ka(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; always @(*) if (0) q = a; assign y = q ^ a; endmodule
module t_kb(input clk, input [3:0] a, output logic [3:0] y, output logic p); logic [3:0] s = 5; always_comb begin p = 0; if (s == 5) p = 1; y = s; end always_ff @(posedge clk) if (p) s <= a; endmodule
module t_kc(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; logic en; always @(posedge clk) en <= a[1]; always @(en) q = q + 1; assign y = q; endmodule
module t_kd(input clk, input [3:0] a, output logic [3:0] y); logic [3:0] q = 3; wire k = 1; always @(k or a) q = k ? a : q; assign y = q; endmodule
