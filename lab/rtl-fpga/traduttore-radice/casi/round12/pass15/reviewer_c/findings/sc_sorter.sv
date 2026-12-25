module t(input clk, input [63:0] d, output logic [63:0] y);
 logic [7:0] a [8]; logic [7:0] x; always_comb begin x=0; for (int i=0;i<8;i++) a[i]=d[8*i+:8]; for (int i=0;i<8-1;i++) for (int j=0;j<8-1-i;j++) if (a[j]>a[j+1]) begin x=a[j]; a[j]=a[j+1]; a[j+1]=x; end end always_ff @(posedge clk) for (int i=0;i<8;i++) y[8*i+:8] <= a[i];
endmodule
