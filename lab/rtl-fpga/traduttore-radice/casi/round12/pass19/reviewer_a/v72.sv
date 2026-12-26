module v72(input clk, input [7:0] u, input [3:0] y, input [4:0] s, output logic [4:0] v);
  wire [7:0] f = u; wire [3:0] n = f[3:0] - u[2:0];
  always_comb begin v = s; v[(f[3:0] - u[2:0]) +: 2] = y[1:0]; end
endmodule
