package p; logic [39:0] pv; logic [39:0] pw = 40'd164235260; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd470702075; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [282:0] o); logic v1; always_latch if (!clk) v1 = rst; wire g2 = clk & v1;
logic v3 = 0; always_ff @(posedge clk) v3 <= ~v3;
always_ff @(posedge clk) p::pv <= p::pf((b + b)) ^ p::pw; always_ff @(posedge clk) if ((a == b)) p::pw <= p::pw + 1;
logic [39:0] v5; always_ff @(negedge clk2 or posedge rst) if (rst) v5 <= 40'd172937492; else v5 <= v5 + ~p::pw;
logic [39:0] v6; always_ff @(posedge g2) v6[19:0] <= p::pv[19:0]; assign v6[39:20] = p::pw[19:0];
logic [39:0] v7, v7t; always_ff @(posedge clk) begin v7t = ~v5; if (v7t[0]) v7t = v7t + p::pv; v7 <= v7t; end
logic v8; always_latch if (!clk) v8 = g2; wire g9 = clk & v8;
logic [39:0] v10; task v10t(input logic [39:0] x); v10 <= x + 40'd1031148173; endtask always_ff @(posedge clk) if (!rst) v10t((a | v5));
logic [39:0] v11; always_latch if (en) v11 = b;
assign o = {p::pv, p::pw, v5, v6, v7, v10, v11, g2, v3, g9}; endmodule
