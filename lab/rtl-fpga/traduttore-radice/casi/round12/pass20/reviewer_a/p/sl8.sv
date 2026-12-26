
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] v, output [7:0] r); if (v[0]) r = v; return v; endfunction logic [7:0] r, x; always_ff @(posedge clk) begin x = f(a, r); o <= r; end reg [7:0] z, y; always @(posedge clk) begin if (a[0]) z = a; y <= z; end assign e = y;
endmodule
