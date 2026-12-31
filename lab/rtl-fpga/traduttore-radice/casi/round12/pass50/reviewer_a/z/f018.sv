module t(input clk, input [7:0] a, output logic [7:0] y);
 function automatic void f(input logic [7:0] x, output logic [7:0] z, inout logic [7:0] w); z = x + w; w = z; endfunction logic [7:0] w; always_comb begin w = a; f(a, y, w); y ^= w; end
endmodule
