package p; logic [0:0] pv; logic [0:0] pw = 1'd1; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd0; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [4:0] o); logic [0:0] v1; always_latch if (clk) v1 = (b & a);
logic [0:0] v2; sb #(0) v2u(.clk(clk2), .x((rst ? b : b)), .y(v2));
logic [0:0] v3; always_ff @(posedge clk or posedge rst) if (rst) v3 <= 1'd1; else v3 <= v3 + (v2 ^ b);
logic [1:0][0:0] v4; sb v4u[1:0](.clk, .x({v3, b}), .y(v4));
assign o = {v1, v2, v3, v4[0], v4[1]}; endmodule
