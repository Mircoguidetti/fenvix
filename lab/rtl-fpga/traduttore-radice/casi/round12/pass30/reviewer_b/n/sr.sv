// t - clk=2
module t(input clk, input s,r, output q,qn, output reg o); nor(q,r,qn); nor(qn,s,q); always @(posedge clk) o<=q; endmodule
