package p; logic [7:0] pv; logic [7:0] pw = 8'd52; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd168; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [57:0] o); logic [7:0] v1; task v1t(input logic [7:0] x); v1 <= x + 8'd49; endtask always_ff @(posedge clk2) if (!en) v1t(a);
logic v2 = 1; always_ff @(negedge clk2) v2 <= ~v2;
logic [7:0] v3; always_latch if (en) v3 = (v1 & a);
logic [7:0] v4; sb #(2) v4u(.clk, .x((v1 & a)), .y()); assign v4 = v4u.s;
logic [7:0] v5; initial v5 = 8'd3; always_ff @(posedge clk2) if (rst) v5 <= v5 - v4;
logic [7:0] v6; always_ff @(negedge v2) if (en) v6 <= v3;
logic [7:0] v7m [4]; logic [7:0] v7; always_ff @(posedge clk) begin if ((v3 >= v4)) v7m[v3[1:0]] <= ~v1; end assign v7 = v7m[v4[1:0]];
bi v8(); ms v8u(.clk, .en(en), .i(v8)); assign v8.d = 8'd157;
assign o = {v1, v3, v4, v5, v6, v7, v8.q, v2, v8.v}; endmodule
