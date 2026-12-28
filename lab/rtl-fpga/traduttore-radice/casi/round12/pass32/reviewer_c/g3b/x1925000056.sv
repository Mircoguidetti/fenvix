package p; logic [3:0] pv; logic [3:0] pw = 4'd0; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd7; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [25:0] o); bi v1(); ms v1u(.clk, .en(!en), .i(v1)); assign v1.d = 4'd0;
logic [3:0] v2; sb #(0) v2u(.clk(clk), .x((v1.q & v1.q)), .y(v2));
logic [3:0] v3; always_ff @(negedge clk2) begin static logic [3:0] q = 4'd15; q = q + (a[2] ? a : a); v3 <= q; end
logic [3:0] v4; always_ff @(negedge clk) if (!v1.v) v4 <= (v1.v ? v2 : v1.q);
logic [3:0] v5; always_ff @(posedge clk or posedge rst) if (rst) v5 <= 4'd15; else v5 <= v5 + (v1.q & v1.q);
logic v6 = 0; always_ff @(negedge clk) v6 <= ~v6;
logic [3:0] v7; always_ff @(posedge v6 or posedge rst) if (rst) v7 <= 4'd7; else v7 <= v7 + ~v2;
assign o = {v1.q, v2, v3, v4, v5, v7, v1.v, v6}; endmodule
