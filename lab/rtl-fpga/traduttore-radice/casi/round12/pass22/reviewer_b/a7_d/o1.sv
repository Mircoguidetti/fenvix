module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1,y2,y3);
task sub(input c, input [7:0] x, output [7:0] r); if (c) r=x; endtask
task k(input c, input [7:0] x, output [7:0] r); begin sub(c,x,r); end endtask
always @(posedge clk) k(c,a,y);
task k2(input c, input [7:0] x, output [7:0] r); begin if (c) r=x; else r[3:0]=x[3:0]; end endtask always @(posedge clk) k2(c,a,y1);
task k3(input c, input [7:0] x, output [7:0] r); integer i; begin i=0; while (i<7+c) begin r[i]=x[i]; i=i+1; end end endtask always @(posedge clk) k3(c,a,y2);
task k4(input c, input [7:0] x, output [7:0] r); integer i; begin i=0; repeat (7) begin r[i]=x[i]; i=i+1; end if (c) r[7]=x[7]; end endtask always @(posedge clk) k4(c,a,y3);
endmodule
