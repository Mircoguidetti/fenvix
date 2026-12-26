module t(input clk, input [31:0] a, input [2:0] s, output logic [7:0] y,e,y1,e1);
logic [3:0] m[4]; always_comb for (int i=0;i<4;i++) m[i]=a[4*i+:4];
always_comb begin y=0; for (int i=0;i<4;i++) unique if (m[i]==1) y=y+1; else if (m[3-i]==2) y=y+2; else y=y+4; end
always_comb begin e=0; for (int i=0;i<4;i++) if (m[i]==1) e=e+1; else if (m[3-i]==2) e=e+2; else e=e+4; end
always_comb begin y1=0; for (int i=0;i<4;i++) unique if (a[i+:2]==1) y1=y1+1; else if (a[i+:2]==2) y1=y1+2; end
always_comb begin e1=0; for (int i=0;i<4;i++) if (a[i+:2]==1) e1=e1+1; else if (a[i+:2]==2) e1=e1+2; end
endmodule
