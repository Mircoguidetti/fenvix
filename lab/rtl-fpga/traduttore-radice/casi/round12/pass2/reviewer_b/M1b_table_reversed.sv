//clk M1b clk=2
module M1b(input clk, input s, input [15:0] d, input [1:0] i, output logic [3:0] y); logic [3:0] t [0:3]; always_comb begin for (int k=0;k<4;k++) if (s) t[k] = d[k*4 +: 4]; else t[3-k] = d[k*4 +: 4]; y = t[i]; end endmodule
