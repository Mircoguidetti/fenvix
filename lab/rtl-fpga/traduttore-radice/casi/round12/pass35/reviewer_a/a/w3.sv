module t(input clk, input a, input b, output reg q); reg p; always @(posedge clk) begin p<=0; if(a) p<=b; end always @(p) q<=b; endmodule
