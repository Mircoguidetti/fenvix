package p; logic [3:0] pv; logic [3:0] pw = 4'd10; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd3; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [15:0] o); logic [3:0] v1; always_ff @(posedge clk) v1 <= $past(b);
logic [3:0] v2m [4]; logic [3:0] v2; always_ff @(posedge clk) begin if ((v1 != b)) v2m[v1[1:0]] <= b; end assign v2 = v2m[a[1:0]];
logic [3:0] v3m [4]; logic [3:0] v3; always_ff @(posedge clk2) begin if (v1[2]) v3m[v2[1:0]] <= b; end assign v3 = v3m[b[1:0]];
logic [3:0] v4; always_ff @(negedge clk or negedge rst) if (!rst) v4 <= 4'd3; else v4 <= v4 + v2;
assign o = {v1, v2, v3, v4}; endmodule
