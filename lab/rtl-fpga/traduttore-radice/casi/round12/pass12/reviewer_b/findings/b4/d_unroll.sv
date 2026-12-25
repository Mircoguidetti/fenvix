//T d_unroll
module d_unroll(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_comb begin y = 0; for (int k=1;k<4;k++) y += (a*k)/(a*k); z = a; end
endmodule
