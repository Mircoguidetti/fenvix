// s20 list with parameter/genvar index
module t(input [15:0] a, output logic [7:0] g); logic [7:0] m [4]; assign m[0] = a[7:0]; assign m[1] = a[15:8]; assign m[2] = a[7:0]; assign m[3] = 0; for (genvar i = 0; i < 1; i++) always @(m[i] or m[i+1]) g = m[i] ^ m[i+1] ^ m[i+2]; endmodule
