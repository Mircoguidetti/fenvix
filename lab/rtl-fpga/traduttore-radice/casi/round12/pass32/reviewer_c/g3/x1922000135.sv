package p; logic [0:0] pv; logic [0:0] pw = 1'd0; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd1; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [7:0] o); logic [0:0] v1; always_ff @(posedge clk or negedge rst) if (!rst) v1 <= 1'd1; else v1 <= v1 + b;
bi v2(); ms v2u(.clk, .en(en), .i(v2)); assign v2.d = (a - a);
logic [0:0] v3; always_comb begin v3 = v1; if (rst) v3 = v3 + v2.q; end
always_ff @(negedge clk) p::pv <= p::pf((b & v1)) ^ p::pw; always_ff @(posedge clk) if (rst) p::pw <= p::pw + 1;
logic [0:0] v5; task v5t(input logic [0:0] x); v5 <= x + 1'd1; endtask always_ff @(posedge clk) if (en) v5t((p::pw ^ v1));
logic [0:0] v6; always_ff @(negedge clk) begin static logic [0:0] q = 1'd1; q = q + b; v6 <= q; end
assign o = {v1, v2.q, v3, p::pv, p::pw, v5, v6, v2.v}; endmodule
