module k10 #(parameter P=16, W=64)(input clk, input [P-1:0][W-1:0] d, input [P-1:0][3:0] s, input [P-1:0] v, output logic [P-1:0][W-1:0] o, output logic [P-1:0] ov);
 always_comb begin o = '0; ov = '0; for (int i=0;i<P;i++) for (int j=0;j<P;j++) if (v[i] && s[i]==4'(j) && !ov[j]) begin o[j] = d[i]; ov[j] = 1; end end
endmodule
