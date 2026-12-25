//T d_voidc
module d_voidc(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
function automatic logic [7:0] f(ref logic [7:0] x); x=x+1; return x; endfunction logic [7:0] t; always_comb begin t=a; void'(f(t)); y=t; z=f(t); end
endmodule
