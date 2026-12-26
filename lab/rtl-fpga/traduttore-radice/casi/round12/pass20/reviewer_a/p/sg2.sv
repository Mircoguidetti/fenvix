package p; function [7:0] f(input [7:0] v); reg [7:0] s; s = s + v; return s; endfunction endpackage
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
import p::*; logic [7:0] x, y; always_ff @(posedge clk) begin x = f(a); o <= x; end logic [7:0] z, y1; always_ff @(posedge clk) begin z = z + a; y1 <= z; end assign e = y1;
endmodule
