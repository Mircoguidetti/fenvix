//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
function automatic void f(input [7:0] x, output [7:0] q, output c); {c, q} = x + 9'd3; endfunction logic c; always_comb begin f(a, y, c); z = c; end
endmodule
