package p; logic [0:0] pv; logic [0:0] pw = 1'd0; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd1; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [5:0] o); logic [0:0] v2; always @(b or a) v2 = b ^ (a + 1'd0);
logic [0:0] v3; sb #(1) v3u(.clk(clk2), .x((a | a)), .y(v3));
logic [0:0] v4; always_ff @(negedge clk) begin static logic [0:0] q = 1'd1; q = q + (b ^ v2); v4 <= q; end
logic [0:0] v5; always_ff @(posedge clk) v5 <= $past(v2);
logic v6; always_latch if (!clk) v6 = en; wire g7 = clk & v6;
logic [0:0] v8; always_comb begin v8 = (v3 + v3); if (g7) v8 = v8 + b; end
assign o = {v2, v3, v4, v5, v8, g7}; endmodule
