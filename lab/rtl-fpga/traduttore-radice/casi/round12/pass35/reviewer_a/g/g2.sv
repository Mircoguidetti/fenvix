module t(input clk, input a, output reg [3:0] q); reg p [0:1]; always @(posedge clk) begin p[0]<=0; if(a) p[0]<=1; end always @(posedge p[0]) q<=q+1; initial q=0; endmodule
