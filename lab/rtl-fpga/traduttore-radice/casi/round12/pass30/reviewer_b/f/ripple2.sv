// t - clk=2
module tff(input c, r, output reg q); always @(posedge c or negedge r) if(!r) q<=0; else q<=!q; endmodule module t(input clk, rst_n, input [3:0] d, output [3:0] q, output reg [3:0] s, output reg [3:0] z); tff a(clk,rst_n,q[0]), b(~q[0],rst_n,q[1]), c(~q[1],rst_n,q[2]), e(~q[2],rst_n,q[3]); always @(posedge clk) s<=q; always @(posedge q[2]) z<=z+d; endmodule
