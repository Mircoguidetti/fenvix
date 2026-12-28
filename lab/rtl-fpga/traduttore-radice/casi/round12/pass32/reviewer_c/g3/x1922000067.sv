package p; logic [7:0] pv; logic [7:0] pw = 8'd230; function automatic logic [7:0] pf(input logic [7:0] x); return x + 8'd186; endfunction endpackage
interface bi; logic [7:0] d, q; logic v; modport m(input d, output q, v); modport s(output d, input q, v); endinterface
module ms(input clk, input en, bi.m i); logic [7:0] st; always_ff @(posedge clk) if (en) st <= i.d + st; assign i.q = st ^ i.d; always_ff @(posedge clk) i.v <= i.d[0]; endmodule
module sb #(parameter int K = 1)(input clk, input logic [7:0] x, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= x + K; assign y = K[0] ? s : s ^ x; endmodule
module t(input clk, input clk2, input en, input rst, input logic [7:0] a, b, output [55:0] o); logic [1:0][7:0] v1; sb v1u[1:0](.clk, .x({a, b}), .y(v1));
logic [7:0] v2; always_ff @(negedge clk or negedge rst) if (!rst) v2 <= 8'd33; else v2 <= v2 + (v1[0] + v1[0]);
logic [7:0] v3; task v3t(input logic [7:0] x); v3 <= x + 8'd251; endtask always_ff @(posedge clk) if (b[7]) v3t(a);
function automatic logic [7:0] v4f(input logic [7:0] x, input logic z); v4f = x; for (int i = 0; i < 3; i++) if (x[i % 8] ^ z) v4f = v4f + 8'd145; endfunction logic [7:0] v4; assign v4 = v4f(a, b[7]);
logic [7:0] v5; always_ff @(posedge clk) v5 <= $past(v1[1]);
logic [7:0] v6; always_ff @(negedge clk) if (rst) v6 <= (v1[0] ^ v2);
assign o = {v1[0], v1[1], v2, v3, v4, v5, v6}; endmodule
