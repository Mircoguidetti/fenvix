module t(input clk, input [7:0] a, output logic [7:0] y,y1);
always_comb begin y=0; for (int i=0;i<3;i++) begin logic [7:0] m; if (i==0) m=a; else m=m+1; y+=m; end end
always_comb begin y1=0; for (int i=0;i<3;i++) begin automatic int m=0; m+=a[i]; y1+=m; end end
endmodule
