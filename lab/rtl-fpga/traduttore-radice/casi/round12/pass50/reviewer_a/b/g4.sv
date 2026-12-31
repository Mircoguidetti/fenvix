module t(input clk, input [3:0][3:0] l, input [3:0][7:0] s, output logic [63:0] b);
 int p;
 always_comb begin p = 0; b = '0; for (int i=0;i<4;i++) begin b[p-2 +: 8] = s[i]; p = p + l[i]; end end
endmodule
