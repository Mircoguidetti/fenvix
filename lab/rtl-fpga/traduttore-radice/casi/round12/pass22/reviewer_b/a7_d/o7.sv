module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1);
task k(input [7:0] x, output [7:0] r); integer i; begin for (i=7;i>0;i=i-1) begin r[i]=x[i-1]; end if (x[7]) r[0]=1; end endtask always @(posedge clk) k(a,y);
task k2(input [7:0] x, output [7:0] r); integer i; begin r=0; for (i=0;i<8;i=i+1) if (x[i]) r=r+1; end endtask always @(posedge clk) k2(a,y1);
endmodule
