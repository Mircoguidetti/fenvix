package p; logic [3:0] pv; logic [3:0] pw = 4'd14; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd13; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [36:0] o); logic [3:0] v1; always_latch if (clk) v1 = a;
logic [3:0] v2; always_latch if (clk2) v2 = (en ? a : a);
function automatic logic [3:0] v3f(input logic [3:0] x, input logic z); v3f = x; for (int i = 0; i < 3; i++) if (x[i % 4] ^ z) v3f = v3f + 4'd10; endfunction logic [3:0] v3; assign v3 = v3f(v2, a[2]);
logic [3:0] v4; always_comb begin v4 = v2; if (v3[0]) v4 = v4 + v1; end
logic [3:0] v5; always_comb case ({en, b[0]}) 0: v5 = b; 1, 2: v5 = v3; 3: v5 = a; endcase
logic v6 = 1; always_ff @(posedge clk) v6 <= ~v6;
logic [3:0] v7; always_latch if (en) v7 = (en ? v3 : b);
always_ff @(negedge clk) p::pv <= p::pf(b) ^ p::pw; always_ff @(posedge clk) if ((v2 < v4)) p::pw <= p::pw + 1;
logic [3:0] v9; always_comb begin v9 = (v5 & p::pv); if (v3[1]) v9 = v9 + p::pw; end
assign o = {v1, v2, v3, v4, v5, v7, p::pv, p::pw, v9, v6}; endmodule
