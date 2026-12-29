module t(input clk, input a, input b, output reg q); reg p [0:1]; always @(posedge clk) begin p[0]<=0; if(a) p[0]<=1; end always @(posedge p[0]) q<=b; endmodule
