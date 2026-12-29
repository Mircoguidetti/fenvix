module t(input clk, input a, input b, output reg q); reg [1:0] p; always @(posedge clk) begin p<=0; if(a) p[0]<=1; end always @(posedge p[0]) q<=b; endmodule
