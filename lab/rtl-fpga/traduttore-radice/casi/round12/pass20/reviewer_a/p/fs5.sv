
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function [7:0] f(input [7:0] v); integer i; begin f = 0; for (i = 0; i < 8; i = i + 1) if (v[i]) f = i; end endfunction assign o = f(a); logic [7:0] z; always_comb begin z = 0; for (int i = 0; i < 8; i++) if (a[i]) z = i; end assign e = z;
endmodule
