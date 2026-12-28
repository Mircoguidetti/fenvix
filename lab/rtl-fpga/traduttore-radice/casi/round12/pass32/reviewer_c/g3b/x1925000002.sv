package p; logic [39:0] pv; logic [39:0] pw = 40'd992874244; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd266741801; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [280:0] o); logic [39:0] v1m [4]; logic [39:0] v1; always_ff @(posedge clk2) begin if (rst) v1m[a[1:0]] <= ~b; end assign v1 = v1m[a[1:0]];
logic [39:0] v2; always_ff @(posedge clk) if (rst) v2 <= (a ^ a);
logic [39:0] v3; task v3t(input logic [39:0] x); v3 <= x + 40'd120997157; endtask always_ff @(posedge clk) if (b[19]) v3t((v2 & v1));
logic v4; always_latch if (!clk) v4 = en; wire g5 = clk & v4;
logic [1:0][39:0] v6; sb v6u[1:0](.clk, .x({b, b}), .y(v6));
logic [39:0] v7m [4]; logic [39:0] v7; always_ff @(negedge g5) begin if (v3[1]) v7m[v6[0][1:0]] <= (v6[1] ^ v2); end assign v7 = v7m[v6[1][1:0]];
logic [39:0] v8; always_ff @(negedge clk2) if (a[31]) v8 <= 40'd873444018;
assign o = {v1, v2, v3, v6[0], v6[1], v7, v8, g5}; endmodule
