
module ti12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] x[8]; initial for(int i=0;i<8;i++) x[i]=8'(i*17+17); logic [7:0] s; initial s=x[3]; always_ff @(posedge clk) if(en) s<=x[a[2:0]]; assign y=s; logic [7:0] r=8'h44; always_ff @(posedge clk) if(en) r<=8'h11*(a[2:0]+1); assign e=r; endmodule 
