package p; logic [0:0] pv; logic [0:0] pw = 1'd0; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd1; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [7:0] o); logic [0:0] v1; always_ff @(posedge clk iff b[0]) v1 <= v1 + a;
logic [0:0] v2; always_comb case ({(a == b), b[0]}) 0: v2 = v1; 1, 2: v2 = (v1 & b); 3: v2 = a; endcase
logic v3 = 0; always_ff @(negedge clk2) v3 <= ~v3;
logic [0:0] v4; always_ff @(posedge clk iff a[0]) v4 <= v4 + b;
function automatic logic [0:0] v5f(input logic [0:0] x, input logic z); v5f = x; for (int i = 0; i < 3; i++) if (x[i % 1] ^ z) v5f = v5f + 1'd1; endfunction logic [0:0] v5; assign v5 = v5f((v4 | v2), !v3);
bi v6(); ms v6u(.clk, .en(v3), .i(v6)); assign v6.d = ~v1;
logic [0:0] v7; always_ff @(posedge clk iff !rst) v7 <= v7 + v4;
assign o = {v1, v2, v4, v5, v6.q, v7, v3, v6.v}; endmodule
