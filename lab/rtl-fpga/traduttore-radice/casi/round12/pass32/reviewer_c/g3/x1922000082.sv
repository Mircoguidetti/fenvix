package p; logic [39:0] pv; logic [39:0] pw = 40'd310238109; function automatic logic [39:0] pf(input logic [39:0] x); return x + 40'd778322414; endfunction endpackage
interface bi; logic [39:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [39:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [39:0] x, output logic [39:0] y); logic [39:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [39:0] a, b, output [159:0] o); logic [39:0] v1m [4]; logic [39:0] v1; always_ff @(posedge clk) begin if (en) v1m[a[1:0]] <= (en ? a : a); end assign v1 = v1m[b[1:0]];
logic [39:0] v2; always_ff @(negedge clk) begin static logic [39:0] q = 40'd193988701; q = q + v1; v2 <= q; end
logic [39:0] v3; always_comb case ({!rst, b[0]}) 0: v3 = v1; 1, 2: v3 = (v1 - b); 3: v3 = a; endcase
logic [39:0] v4; initial v4 = 40'd778025214; always_ff @(negedge clk) if (en) v4 <= v4 - v1;
assign o = {v1, v2, v3, v4}; endmodule
