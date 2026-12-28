package p; logic [39:0] pv; logic [39:0] pw = 40'd433280484; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd756777028; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [159:0] o); logic [39:0] v1; always_ff @(negedge clk2) v1[19:0] <= a[19:0]; always_ff @(posedge clk) v1[39:20] <= b[19:0];
logic [39:0] v2, v2t; always_ff @(posedge clk) begin v2t = a; if (v2t[0]) v2t = v2t + (a | v1); v2 <= v2t; end
logic [39:0] v3; always_ff @(posedge clk) begin static logic [39:0] q = 40'd810269446; q = q + v1; v3 <= q; end
logic [39:0] v4; always_ff @(posedge clk) if (en) v4 <= (rst ? v2 : v3);
assign o = {v1, v2, v3, v4}; endmodule
