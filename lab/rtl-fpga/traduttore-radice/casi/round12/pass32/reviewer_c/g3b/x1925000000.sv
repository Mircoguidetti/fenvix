package p; logic [7:0] pv; logic [7:0] pw = 8'd68; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd76; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [79:0] o); logic [7:0] v1; always_ff @(negedge clk2 or posedge rst) if (rst) v1 <= 8'd6; else v1 <= v1 + a;
logic [7:0] v2; always @(a or v1) v2 = a ^ (v1 + 8'd173);
logic [7:0] v3m [4]; logic [7:0] v3; always_ff @(posedge clk) begin if (rst) v3m[v2[1:0]] <= (en ? a : v1); end assign v3 = v3m[b[1:0]];
logic [1:0][7:0] v4; sb v4u[1:0](.clk, .x({v3, a}), .y(v4));
logic [7:0] v5; always @(v3 or b) v5 = v3 ^ (b + 8'd44);
logic [7:0] v6; initial v6 = 8'd61; always_ff @(posedge clk) if (en) v6 <= v6 - v4[1];
logic [7:0] v7; always_ff @(posedge clk) v7[3:0] <= v5[3:0]; always_ff @(posedge clk) v7[7:4] <= v6[3:0];
logic [7:0] v8m [4]; logic [7:0] v8; always_ff @(posedge clk2) begin if ((v5 == b)) v8m[v1[1:0]] <= (v7[4] ? v4[0] : a); end assign v8 = v8m[v4[0][1:0]];
logic [7:0] v9; always_ff @(posedge clk) begin static logic [7:0] q = 8'd214; q = q + (!en ? v7 : v6); v9 <= q; end
assign o = {v1, v2, v3, v4[0], v4[1], v5, v6, v7, v8, v9}; endmodule
