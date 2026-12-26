module sm(input clk, input [7:0] a, output reg [7:0] q); reg [7:0] acc; 
task add(input [7:0] x); reg [7:0] s; begin s=acc^x; acc<=s; if (s[0]) q<=s; end endtask always @(posedge clk) add(a); initial acc=0; endmodule
module t(input clk, input [7:0] a, input c, output [7:0] y,y1); sm u(clk,a,y); sm v(clk,a+8'd1,y1); endmodule
