package p; logic [0:0] pv; logic [0:0] pw = 1'd1; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd1; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [8:0] o); logic [0:0] v1; sb #(1) v1u(.clk(clk2), .x((b & a)), .y(v1));
logic [0:0] v2; initial v2 = 1'd0; always_ff @(posedge clk) if (rst) v2 <= v2 - b;
logic [0:0] v3; always @(v1 or v1) v3 = v1 ^ (v1 + 1'd1);
logic [0:0] v4; always_ff @(posedge clk) if (en) v4 <= (a[0] ? a : v3);
logic [0:0] v5; always_latch if (!clk) v5 = (v2 | v3);
logic [0:0] v6, v6t; always_ff @(negedge clk2) begin v6t = (a + v1); if (v6t[0]) v6t = v6t + (en ? v2 : v2); v6 <= v6t; end
logic [0:0] v7; always_ff @(posedge clk iff en) v7 <= v7 + v4;
logic [0:0] v8, v8t; always_ff @(negedge clk2) begin v8t = (v2 & b); if (v8t[0]) v8t = v8t + (v1 ^ a); v8 <= v8t; end
logic [0:0] v9; always_ff @(posedge clk) v9 <= $past(v5);
assign o = {v1, v2, v3, v4, v5, v6, v7, v8, v9}; endmodule
