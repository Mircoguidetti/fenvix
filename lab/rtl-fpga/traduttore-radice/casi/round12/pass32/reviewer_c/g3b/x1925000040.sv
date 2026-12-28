package p; logic [3:0] pv; logic [3:0] pw = 4'd15; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd10; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [15:0] o); logic [3:0] v1; always_comb begin v1 = (b | b); if (b[0]) v1 = v1 + a; end
logic [3:0] v2; always_ff @(posedge clk) v2 <= $past(v1);
logic [3:0] v3; always_ff @(posedge clk iff rst) v3 <= v3 + v2;
logic [3:0] v4; sb #(2) v4u(.clk, .x(a), .y()); assign v4 = v4u.s;
assign o = {v1, v2, v3, v4}; endmodule
