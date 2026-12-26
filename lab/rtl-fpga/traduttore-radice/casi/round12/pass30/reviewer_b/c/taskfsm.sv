// t - clk=2
module t(input clk, rst, input [7:0] cmd, input go, output reg [7:0] a, b, output reg [1:0] s, output reg z);
 reg [7:0] tmp; reg [1:0] n;
 task clear; begin a<=0; b<=0; s<=0; end endtask
 task load(input [7:0] v, input sel); begin tmp=v^8'h5a; if(sel) a<=tmp; else b<=tmp; end endtask
 task automatic add3(input [7:0] p, output [7:0] q); q=p+3; endtask
 always @(posedge clk) begin z<=0; if(rst) clear; else case(s) 0: if(go) begin load(cmd,cmd[0]); s<=1; end 1: begin add3(a,n); s<=2; b<=b+n; end 2: begin z<=a==b; s<=cmd[1:0]; end 3: begin load(a+b,1'b1); clear; end endcase end
endmodule
