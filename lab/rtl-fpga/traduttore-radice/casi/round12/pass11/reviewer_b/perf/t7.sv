// top=t
module t(input clk, input [1023:0] r, output logic [9:0] i, output logic v, output logic [10:0] c, output logic [1023:0] oh); always_comb begin i='0; v=0; for (int k=0;k<1024;k++) if (r[k]&&!v) begin i=10'(k); v=1; end c='0; for (int k=0;k<1024;k++) c+=r[k]; oh='0; for (int k=0;k<1024;k++) if (r[k]) begin oh[k]=1; break; end end endmodule
