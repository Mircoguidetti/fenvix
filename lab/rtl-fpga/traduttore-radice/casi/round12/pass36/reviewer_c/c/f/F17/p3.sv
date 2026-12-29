module t(input logic [7:0] g, output logic [7:0] b); assign b[7] = g[7]; for (genvar i=0;i<7;i++) assign b[i] = b[i+1] ^ g[i]; endmodule
