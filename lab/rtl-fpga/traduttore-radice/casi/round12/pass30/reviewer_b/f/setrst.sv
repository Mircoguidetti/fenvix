// t - clk=2
module t(input clk, input set_n, rst_n, input [3:0] d, output reg [3:0] q, output reg [3:0] r); always @(posedge clk or negedge rst_n or negedge set_n) if(!rst_n) q<=0; else if(!set_n) q<=4'hf; else q<=d+q; always @(posedge clk or posedge q[3]) if(q[3]) r<=0; else r<=r+1; endmodule
