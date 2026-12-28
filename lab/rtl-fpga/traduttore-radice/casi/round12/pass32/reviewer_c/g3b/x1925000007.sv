package p; logic [3:0] pv; logic [3:0] pw = 4'd4; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd0; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [28:0] o); always_ff @(posedge clk) p::pv <= p::pf(~b) ^ p::pw; always_ff @(posedge clk) if (rst) p::pw <= p::pw + 1;
logic v2 = 1; always_ff @(posedge clk2) v2 <= ~v2;
logic [3:0] v3; always_ff @(posedge clk) v3 <= $past(p::pv);
logic [3:0] v4m [4]; logic [3:0] v4; always_ff @(posedge clk) begin if (rst) v4m[a[1:0]] <= ~p::pv; end assign v4 = v4m[a[1:0]];
logic [3:0] v5; always_ff @(posedge clk or posedge rst) if (rst) v5 <= 4'd14; else v5 <= v5 + v3;
logic [3:0] v6; sb #(3) v6u(.clk(clk2), .x(4'd6), .y(v6));
logic [3:0] v7; sb #(2) v7u(.clk, .x((v6 | p::pw)), .y()); assign v7 = v7u.s;
assign o = {p::pv, p::pw, v3, v4, v5, v6, v7, v2}; endmodule
