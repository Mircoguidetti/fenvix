//clk forvar clk=2
module forvar(input clk, input [3:0] n, input [15:0] d, output logic [4:0] c); always_comb begin c = 0; for (int i=0;i<n;i++) c += d[i]; end endmodule
