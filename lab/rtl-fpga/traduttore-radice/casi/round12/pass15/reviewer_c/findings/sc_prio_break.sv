module t(input clk, input [31:0] s, output logic [7:0] y, output logic v);
 always_comb begin y=0; v=0; for (int i=0;i<32;i++) if (s[i]) begin y = 8'(i); v=1; break; end end
endmodule
