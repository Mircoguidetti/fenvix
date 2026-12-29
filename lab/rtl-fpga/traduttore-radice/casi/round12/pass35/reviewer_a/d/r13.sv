module t(input clk, input s, input r, input d, output reg q); always @(posedge clk or posedge s or posedge r) if(r) q<=0; else if(s) q<=1; else q<=d; endmodule
