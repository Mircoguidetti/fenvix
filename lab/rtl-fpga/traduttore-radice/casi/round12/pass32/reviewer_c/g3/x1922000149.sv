package p; logic [39:0] pv; logic [39:0] pw = 40'd366731976; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd790494312; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [160:0] o); function automatic logic [39:0] v1f(input logic [39:0] x, input logic z); v1f = x; for (int i = 0; i < 3; i++) if (x[i % 40] ^ z) v1f = v1f + 40'd460382565; endfunction logic [39:0] v1; assign v1 = v1f(~a, a[11]);
logic [39:0] v2; always_comb begin v2 = (a ^ b); if (rst) v2 = v2 + a; end
logic [39:0] v3; always_ff @(posedge clk) if (rst) v3 <= (rst ? b : v1);
logic v4; always_latch if (!clk) v4 = a[12]; wire g5 = clk & v4;
logic [39:0] v6, v6t; always_ff @(posedge clk) begin v6t = (g5 ? v3 : a); if (v6t[0]) v6t = v6t + (v2 | v2); v6 <= v6t; end
assign o = {v1, v2, v3, v6, g5}; endmodule
