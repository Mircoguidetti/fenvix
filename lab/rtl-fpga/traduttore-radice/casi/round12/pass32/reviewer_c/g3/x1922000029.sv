package p; logic [39:0] pv; logic [39:0] pw = 40'd757439181; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd227033573; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [280:0] o); logic [39:0] v1; always_ff @(posedge clk) v1 <= $past(a);
always_ff @(posedge clk2) p::pv <= p::pf(v1) ^ p::pw; always_ff @(posedge clk) if (rst) p::pw <= p::pw + 1;
logic [39:0] v3; always_ff @(posedge clk) v3 <= $past(a);
logic [39:0] v4; sb #(0) v4u(.clk(clk), .x((p::pw | a)), .y(v4));
logic [39:0] v5; always_comb begin v5 = (v3 - a); if (en) v5 = v5 + b; end
bi v6(); ms v6u(.clk, .en(b[29]), .i(v6)); assign v6.d = b;
assign o = {v1, p::pv, p::pw, v3, v4, v5, v6.q, v6.v}; endmodule
