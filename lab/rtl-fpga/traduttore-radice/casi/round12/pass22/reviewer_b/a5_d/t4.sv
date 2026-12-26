module t(input clk, input [7:0] a, input [2:0] s, output logic [7:0] y,y1,y2);
task automatic wr(input [2:0] i, input v, ref logic [7:0] r); r[i]=v; endtask
always_ff @(posedge clk) begin logic [7:0] t; t=a; wr(s,1,t); for (int i=0;i<8;i++) begin if (i==s) continue; if (t[i]) break; t[i]=1; end y<=t; end
always_ff @(posedge clk) begin : blk integer i; y1<=a; for (i=7;i>=0;i=i-1) begin : l if (a[i]) begin y1<=i; disable blk; end end end
always_ff @(posedge clk) begin int k; k=0; do begin y2[k]<=a[7-k]; k++; end while (k<8); end
endmodule
