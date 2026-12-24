module l_rep(input clk,input [2:0] n,input d,output reg [7:0] s);always @(posedge clk) repeat(n) s<={s[6:0],d}; endmodule
