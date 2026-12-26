
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] v); reg [7:0] t; begin t = t + v; f = t; end endfunction always_ff @(posedge clk) o <= f(a); logic [7:0] z, y; always_ff @(posedge clk) begin z = z + a; y <= z; end assign e = y;
endmodule
