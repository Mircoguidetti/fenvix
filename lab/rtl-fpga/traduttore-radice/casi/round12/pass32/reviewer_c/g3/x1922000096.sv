package p; logic [0:0] pv; logic [0:0] pw = 1'd1; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd0; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [9:0] o); logic [0:0] v1; always_ff @(negedge clk) begin static logic [0:0] q = 1'd0; q = q + ~a; v1 <= q; end
logic [0:0] v2; always_ff @(posedge clk) v2 <= $past(v1);
always_ff @(posedge clk) p::pv <= p::pf(v1) ^ p::pw; always_ff @(posedge clk) if (en) p::pw <= p::pw + 1;
bi v4(); ms v4u(.clk, .en(rst), .i(v4)); assign v4.d = (rst ? p::pv : v2);
logic [0:0] v5; initial v5 = 1'd0; always_ff @(negedge clk2) if (!en) v5 <= v5 - p::pv;
logic [0:0] v6; sb #(2) v6u(.clk, .x((b - v4.q)), .y()); assign v6 = v6u.s;
logic [0:0] v7, v7t; always_ff @(posedge clk) begin v7t = ~b; if (v7t[0]) v7t = v7t + v5; v7 <= v7t; end
logic [0:0] v8; initial v8 = 1'd0; always_ff @(negedge clk2) if (v4.v) v8 <= v8 - v1;
assign o = {v1, v2, p::pv, p::pw, v4.q, v5, v6, v7, v8, v4.v}; endmodule
