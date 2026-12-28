package p; logic [0:0] pv; logic [0:0] pw = 1'd1; function automatic logic [0:0] pf(input logic [0:0] x); return x + 1'd0; endfunction endpackage
interface bi; logic [0:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [0:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [0:0] x, output logic [0:0] y); logic [0:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [0:0] a, b, output [7:0] o); logic [0:0] v1; always_ff @(posedge clk) begin static logic [0:0] q = 1'd0; q = q + b; v1 <= q; end
bi v2(); ms v2u(.clk, .en(rst), .i(v2)); assign v2.d = (a | b);
logic [0:0] v3; always_comb case ({en, v2.q[0]}) 0: v3 = v1; 1, 2: v3 = b; 3: v3 = a; endcase
logic [0:0] v4; always_latch if (en) v4 = 1'd0;
logic [0:0] v5; always_latch if (!clk) v5 = (a | v3);
logic [0:0] v6; always_comb case ({en, v5[0]}) 0: v6 = v5; 1, 2: v6 = a; 3: v6 = a; endcase
logic [0:0] v7; sb #(2) v7u(.clk, .x(b), .y()); assign v7 = v7u.s;
assign o = {v1, v2.q, v3, v4, v5, v6, v7, v2.v}; endmodule
