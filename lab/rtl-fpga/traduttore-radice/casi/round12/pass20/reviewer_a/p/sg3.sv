package p; function [7:0] f(input [7:0] v); reg [7:0] s; s = s + v; return s; endfunction endpackage module u(input clk, input [7:0] v, output logic [7:0] y); always_ff @(posedge clk) y <= p::f(v); endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x, y; u u1(clk, a, x); u u2(clk, b, y); assign o = x ^ y; logic [7:0] z = 0; logic [7:0] m; always_ff @(posedge clk) begin z <= z + a + b; end assign e = o;
endmodule
