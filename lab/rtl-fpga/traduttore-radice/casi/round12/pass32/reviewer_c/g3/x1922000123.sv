package p; logic [7:0] pv; logic [7:0] pw = 8'd146; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd2; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [31:0] o); logic [7:0] v1; always_ff @(posedge clk2) if ((b == b)) v1 <= (rst ? a : b);
logic [7:0] v2; always_ff @(posedge clk iff en) v2 <= v2 + a;
logic [7:0] v3; always_latch if (clk) v3 = (v2 + v1);
logic [7:0] v4; task v4t(input logic [7:0] x); v4 <= x + 8'd86; endtask always_ff @(posedge clk) if ((v3 == a)) v4t(~v2);
assign o = {v1, v2, v3, v4}; endmodule
