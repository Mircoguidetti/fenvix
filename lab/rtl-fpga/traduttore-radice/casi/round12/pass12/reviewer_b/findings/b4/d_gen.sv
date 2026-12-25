//T d_gen
module d_gen(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
for (genvar g=0;g<2;g++) begin : G wire [7:0] w = g ? a : b; wire [7:0] u = a / w; end assign y = G[0].u, z = G[1].u;
endmodule
