module q10(input clk, input d, input a_rst, s_set, output reg q, qb); always @(posedge clk, posedge a_rst, posedge s_set) if(a_rst) q<=0; else if(s_set) q<=1; else q<=d; always @* qb=~q; endmodule
