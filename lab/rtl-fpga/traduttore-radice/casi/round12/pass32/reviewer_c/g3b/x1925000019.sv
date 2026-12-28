package p; logic [0:0] pv; logic [0:0] pw = 1'd0; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd1; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [4:0] o); logic [0:0] v1; always_ff @(posedge clk2) begin static logic [0:0] q = 1'd0; q = q + 1'd1; v1 <= q; end
logic [0:0] v2m [4]; logic [0:0] v2; always_ff @(posedge clk2) begin if (rst) v2m[v1[0:0]] <= (v1 - a); end assign v2 = v2m[v1[0:0]];
logic [0:0] v3; always_ff @(posedge clk2 or negedge rst) if (!rst) v3 <= 1'd0; else v3 <= v3 + ((b >= b) ? v2 : v1);
logic [0:0] v4; always_ff @(posedge clk iff b[0]) v4 <= v4 + b;
logic [0:0] v5; always_ff @(posedge clk2) if (rst) v5 <= (v3 + v2);
assign o = {v1, v2, v3, v4, v5}; endmodule
