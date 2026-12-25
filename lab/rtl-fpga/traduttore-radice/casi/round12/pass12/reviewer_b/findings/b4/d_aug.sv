//T d_aug
module d_aug(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_comb begin y = a; y /= a; z = b; z /= z; end
endmodule
