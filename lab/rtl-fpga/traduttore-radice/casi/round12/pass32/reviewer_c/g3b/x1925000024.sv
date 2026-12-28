package p; logic [3:0] pv; logic [3:0] pw = 4'd2; function automatic logic [3:0] pf(input logic [3:0] x); return x + 4'd15; endfunction endpackage
interface bi; logic [3:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [3:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [3:0] x, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [3:0] a, b, output [33:0] o); logic [3:0] v1; always_ff @(posedge clk) v1 <= $past(a);
bi v2(); ms v2u(.clk, .en((v1 >= b)), .i(v2)); assign v2.d = (v1 + v1);
logic [3:0] v3; initial v3 = 4'd6; always_ff @(negedge clk2) if (v1[3]) v3 <= v3 - b;
logic v4 = 0; always_ff @(posedge v2.v) v4 <= ~v4;
logic [3:0] v5m [4]; logic [3:0] v5; always_ff @(posedge clk2) begin if ((v2.q < v2.q)) v5m[a[1:0]] <= (a ^ v2.q); end assign v5 = v5m[v1[1:0]];
logic [3:0] v6; always_ff @(negedge clk2) v6[1:0] <= v2.q[1:0]; assign v6[3:2] = v5[1:0];
logic [3:0] v7; initial v7 = 4'd10; always_ff @(negedge clk) if (en) v7 <= v7 - v2.q;
logic [3:0] v8; task v8t(input logic [3:0] x); v8 <= x + 4'd9; endtask always_ff @(posedge clk2) if (a[0]) v8t((b - v3));
logic [3:0] v9; sb #(2) v9u(.clk(v4), .x(4'd3), .y(v9));
assign o = {v1, v2.q, v3, v5, v6, v7, v8, v9, v2.v, v4}; endmodule
