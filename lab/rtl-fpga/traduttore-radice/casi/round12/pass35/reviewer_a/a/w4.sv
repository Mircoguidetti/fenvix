module t(input clk, input a, input b, output reg q); reg p; wire g=p; always @(posedge clk) begin p<=0; if(a) p<=1; end always @(posedge g) q<=b; endmodule
