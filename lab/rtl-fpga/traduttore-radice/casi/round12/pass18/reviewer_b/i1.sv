interface vi(); logic v; logic [3:0] d; modport s(input v, d); modport m(output v, d); endinterface
module ed(input clk, vi.s a, vi.s b, output logic y, z, output logic [3:0] pa, pb); always_ff @(posedge clk) begin y <= $rose(a.v); z <= $rose(b.v); pa <= $past(a.d); pb <= $past(b.d); end endmodule
module t_i1(input clk, input v0, v1, input [3:0] d0, d1, output y, z, output [3:0] pa, pb, output bad); vi i0(), i1(); assign i0.v = v0, i1.v = v1, i0.d = d0, i1.d = d1; ed e(clk, i0, i1, y, z, pa, pb);
 logic a, b, g, h; logic [3:0] x, w, k, l; always_ff @(posedge clk) begin a <= v0; b <= v1; g <= v0 & !a; h <= v1 & !b; x <= d0; w <= d1; k <= x; l <= w; end assign bad = {y, z, pa, pb} != {g, h, k, l}; endmodule
module lf2(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module t_i2(input clk, input v0, v1, output logic y, z, output bad); lf2 u0(clk, v0, ), u1(clk, v1, ); always_ff @(posedge clk) begin y <= $rose(u0.q); z <= $rose(u1.q); end
 logic a, b, c, d, g, h; always_ff @(posedge clk) begin a <= v0; b <= v1; c <= a; d <= b; g <= a & !c; h <= b & !d; end assign bad = {y, z} != {g, h}; endmodule
module t_i3(input clk, input [1:0] v, output logic [1:0] y, output bad); vi i[2](); for (genvar k = 0; k < 2; k++) begin : g assign i[k].v = v[k]; always_ff @(posedge clk) y[k] <= $rose(i[k].v); end
 logic [1:0] p, g1; always_ff @(posedge clk) begin p <= v; g1 <= v & ~p; end assign bad = y != g1; endmodule
module t_i4(input clk, input [7:0] a, output logic [3:0] y, z, output bad); typedef struct packed { logic [3:0] h, l; } s_t; s_t s; assign s = a; always_ff @(posedge clk) begin y <= $past(s.h); z <= $past(s.l); end logic [7:0] p, q; always_ff @(posedge clk) begin p <= a; q <= p; end assign bad = {y, z} != q; endmodule
module t_i5(input clk, input [1:0] rq, output logic [1:0] y, output bad); // edge detector written in a function-less generate, register in the block
 for (genvar i = 0; i < 2; i++) begin : ch logic st; always_ff @(posedge clk) st <= rq[i]; always_ff @(posedge clk) if ($rose(st)) y[i] <= ~y[i]; end
 logic [1:0] s, p, t; always_ff @(posedge clk) begin s <= rq; p <= s; t <= t ^ (s & ~p); end assign bad = y != t; endmodule
