package p; logic [7:0] pv; logic [7:0] pw = 8'd107; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd100; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [71:0] o); logic [7:0] v1; always_ff @(posedge clk) v1[3:0] <= a[3:0]; always_ff @(posedge clk2) v1[7:4] <= b[3:0];
logic [7:0] v2; initial v2 = 8'd116; always_ff @(negedge clk2) if (a[1]) v2 <= v2 - a;
logic [1:0][7:0] v3; sb v3u[1:0](.clk, .x({a, b}), .y(v3));
logic [7:0] v4; always_comb begin v4 = v2; if ((a >= v1)) v4 = v4 + v3[0]; end
logic [7:0] v5, v5t; always_ff @(negedge clk2) begin v5t = v3[1]; if (v5t[0]) v5t = v5t + b; v5 <= v5t; end
logic [7:0] v6; always @(v2 or b) v6 = v2 ^ (b + 8'd251);
logic [1:0][7:0] v7; sb v7u[1:0](.clk, .x({a, v1}), .y(v7));
assign o = {v1, v2, v3[0], v3[1], v4, v5, v6, v7[0], v7[1]}; endmodule
