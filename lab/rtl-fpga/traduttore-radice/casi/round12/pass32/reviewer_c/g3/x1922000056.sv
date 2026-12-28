package p; logic [39:0] pv; logic [39:0] pw = 40'd505802752; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd342370496; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [200:0] o); logic [39:0] v1; always_ff @(negedge clk) begin static logic [39:0] q = 40'd307517004; q = q + ~a; v1 <= q; end
logic [39:0] v2; always_latch if (en) v2 = (v1 | v1);
logic [39:0] v3; initial v3 = 40'd617167488; always_ff @(negedge clk2) if ((v1 >= b)) v3 <= v3 - b;
logic [39:0] v4; task v4t(input logic [39:0] x); v4 <= x + 40'd947501169; endtask always_ff @(posedge clk) if (v1[14]) v4t((a + b));
logic v5 = 1; always_ff @(posedge clk2) v5 <= ~v5;
logic [39:0] v6; always_ff @(negedge v5) if (v2[39]) v6 <= (b - v2);
assign o = {v1, v2, v3, v4, v6, v5}; endmodule
