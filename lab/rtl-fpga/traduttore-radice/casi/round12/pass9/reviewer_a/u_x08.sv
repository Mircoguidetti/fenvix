module t(input clk, input [2:0] a, output [2:0] r1, r2, r3); logic [2:0] d1, s1, d2, s2; 
 always_comb begin /* verilator unroll_disable */ for (int i=0;i<3;++i) begin r1[i]=s1[i]; d1[i]=a[i]; end end assign s1[2:1]=d1[2:1]; assign s1[0]=d1[0];
 always_comb begin /* verilator unroll_disable */ for (int i=0;i<3;++i) begin r2[i]=s2[i]; d2[i]=a[i]; end end assign s2=d2;
 always_comb begin r3 = s1; for (int i=0;i<3;++i) r3[i] = r3[i] ^ d2[2-i]; end endmodule
