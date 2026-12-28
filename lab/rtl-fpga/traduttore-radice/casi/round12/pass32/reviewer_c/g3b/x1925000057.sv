package p; logic [39:0] pv; logic [39:0] pw = 40'd192877975; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd525876451; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [361:0] o); always_ff @(posedge clk) p::pv <= p::pf(a) ^ p::pw; always_ff @(posedge clk) if ((b < b)) p::pw <= p::pw + 1;
logic [39:0] v2; initial v2 = 40'd780323351; always_ff @(negedge clk2) if (rst) v2 <= v2 - a;
logic [39:0] v3; always_ff @(posedge clk) if ((b < a)) v3 <= (p::pv - p::pv);
logic v4 = 0; always_ff @(posedge clk2) v4 <= ~v4;
logic [39:0] v5; task v5t(input logic [39:0] x); v5 <= x + 40'd353119485; endtask always_ff @(posedge clk) if (v4) v5t(v2);
bi v6(); ms v6u(.clk, .en(!en), .i(v6)); assign v6.d = (b & v5);
logic [39:0] v7; always_ff @(negedge v6.v) v7[19:0] <= p::pw[19:0]; always_ff @(posedge clk2) v7[39:20] <= v6.q[19:0];
logic [39:0] v8; always_comb case ({v5[2], a[0]}) 0: v8 = v6.q; 1, 2: v8 = (a ^ v2); 3: v8 = v7; endcase
logic [39:0] v9, v9t; always_ff @(negedge v6.v) begin v9t = ((a >= v3) ? b : v8); if (v9t[0]) v9t = v9t + ~v5; v9 <= v9t; end
assign o = {p::pv, p::pw, v2, v3, v5, v6.q, v7, v8, v9, v4, v6.v}; endmodule
