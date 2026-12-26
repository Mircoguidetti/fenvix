
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic [7:0] f(input [7:0] v, output [7:0] r); r = v + 1; return v; endfunction always_comb begin logic [7:0] r, x; x = f(a, r); o = x + r; end assign e = a + 8'(a + 1);
endmodule
