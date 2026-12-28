module wor1(input clk, input [3:0] a, output logic [3:0] g); logic [3:0] c; always_comb for(int i=0;i<4;i++) begin c[i]= i==0? a[0] : a[i]&c[i-1]; end assign g=c; endmodule
