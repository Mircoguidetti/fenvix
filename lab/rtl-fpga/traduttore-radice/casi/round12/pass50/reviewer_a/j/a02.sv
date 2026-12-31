module t(input clk, input [7:0] a, output logic [2:0] i, output logic f, output logic [3:0] n);
 always_comb begin f=0; i=0; n=0; for (int k=0;k<8;k++) begin if (a[k]) begin if (f) continue; f=1; i=k[2:0]; end else if (!f) n=n+1; if (k==6 && f) break; end end
endmodule
