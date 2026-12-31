module t(input clk, input [3:0] i, input a, input [63:0] d, output logic y, output logic [64:0] s);
 assign s[63:0] = d; wire [5:0] k = {i, 2'd0};
 always_comb begin y = s[64 - k]; s[64] = a; end
endmodule
