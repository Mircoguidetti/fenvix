package p; logic [7:0] pv; logic [7:0] pw = 8'd222; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd140; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [39:0] o); always_ff @(posedge clk2) p::pv <= p::pf(~a) ^ p::pw; always_ff @(posedge clk) if (!rst) p::pw <= p::pw + 1;
logic [7:0] v2; initial v2 = 8'd151; always_ff @(posedge clk) if (rst) v2 <= v2 - p::pv;
logic [7:0] v3; always_comb begin v3 = (a | v2); if (rst) v3 = v3 + v2; end
logic [7:0] v4; always_comb case ({rst, p::pw[0]}) 0: v4 = v2; 1, 2: v4 = p::pv; 3: v4 = v3; endcase
assign o = {p::pv, p::pw, v2, v3, v4}; endmodule
