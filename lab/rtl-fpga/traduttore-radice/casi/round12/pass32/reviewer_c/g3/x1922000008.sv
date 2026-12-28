package p; logic [39:0] pv; logic [39:0] pw = 40'd384183752; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd443473796; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [320:0] o); logic [39:0] v1; always_ff @(posedge clk2 or posedge rst) if (rst) v1 <= 40'd35590874; else v1 <= v1 + a;
bi v2(); ms v2u(.clk, .en(en), .i(v2)); assign v2.d = (b | b);
logic [39:0] v3, v3t; always_ff @(negedge v2.v) begin v3t = (b ^ a); if (v3t[0]) v3t = v3t + (b[20] ? a : v2.q); v3 <= v3t; end
logic [39:0] v4; task v4t(input logic [39:0] x); v4 <= x + 40'd914753623; endtask always_ff @(posedge clk) if (en) v4t((v2.q | a));
logic [39:0] v5; always_ff @(posedge clk or posedge rst) if (rst) v5 <= 40'd963137718; else v5 <= v5 + v3;
logic [39:0] v6; always_ff @(negedge clk2) v6[19:0] <= v5[19:0]; always_ff @(negedge v2.v) v6[39:20] <= v2.q[19:0];
logic [39:0] v7m [4]; logic [39:0] v7; always_ff @(posedge clk) begin if (rst) v7m[v1[1:0]] <= (en ? a : a); end assign v7 = v7m[v4[1:0]];
function automatic logic [39:0] v8f(input logic [39:0] x, input logic z); v8f = x; for (int i = 0; i < 3; i++) if (x[i % 40] ^ z) v8f = v8f + 40'd920764497; endfunction logic [39:0] v8; assign v8 = v8f((v3 ^ v2.q), v2.q[39]);
assign o = {v1, v2.q, v3, v4, v5, v6, v7, v8, v2.v}; endmodule
