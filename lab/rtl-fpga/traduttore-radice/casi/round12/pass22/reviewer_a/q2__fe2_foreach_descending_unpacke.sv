// fe2 foreach descending unpacked
module t(input [31:0] s, output logic [3:0] g, h); logic [7:0] m [3:0]; assign m[0]=s[7:0]; assign m[1]=s[15:8]; assign m[2]=s[23:16]; assign m[3]=s[31:24];
always_comb begin g = 0; foreach (m[i]) if (m[i][0]) g = i + 1; end
always_comb begin h = 0; for (int i = 3; i >= 0; i--) if (m[i][0]) h = i + 1; end endmodule
