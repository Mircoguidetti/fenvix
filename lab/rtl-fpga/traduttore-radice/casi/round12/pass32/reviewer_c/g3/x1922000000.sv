package p; logic [39:0] pv; logic [39:0] pw = 40'd225455882; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd769411714; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [200:0] o); logic [39:0] v1m [4]; logic [39:0] v1; always_ff @(posedge clk) begin if (!en) v1m[b[1:0]] <= (a | b); end assign v1 = v1m[b[1:0]];
bi v2(); ms v2u(.clk, .en(!en), .i(v2)); assign v2.d = (a ^ a);
logic [39:0] v3; always_ff @(posedge clk) if (a[29]) v3 <= 40'd911127414;
logic [39:0] v4; always_ff @(posedge clk iff v2.q[16]) v4 <= v4 + v3;
logic [39:0] v5; always_ff @(negedge clk or posedge rst) if (rst) v5 <= 40'd822811479; else v5 <= v5 + (v2.q ^ v3);
assign o = {v1, v2.q, v3, v4, v5, v2.v}; endmodule
