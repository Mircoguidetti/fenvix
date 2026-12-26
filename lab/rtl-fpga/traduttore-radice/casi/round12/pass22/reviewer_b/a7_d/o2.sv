module t(input clk, input [7:0] a, input c, output reg [7:0] y,y1,y2,y3);
function g(input [7:0] x, output [7:0] r); begin g=x[0]; case (x[2:0]) 0: r=x; 1: r=1; 2: r=2; 3,4,5,6: r=~x; endcase end endfunction
reg z; always @(posedge clk) begin z=g(a,y); end
task k1(input [7:0] x, output [3:0] h, output [3:0] l); {h,l[3:1]}=x[7:1]; endtask always @(posedge clk) begin k1(a,y1[7:4],y1[3:0]); end
task k2(input [7:0] x, output [7:0] r); casez (x[1:0]) 2'b1?: r=x; 2'b?1: r=~x; endcase endtask always @(posedge clk) k2(a,y2);
task k3(input [7:0] x, output [7:0] r); begin r=r+x; end endtask always @(posedge clk) k3(a,y3);
endmodule
