module t(input clk, input a, input [1:0] i, output reg [3:0] q); reg [3:0] p; always @(posedge clk) begin p<=0; if(a) p<=4'd1<<i; end always @(posedge p[0]) q<=q+1; initial q=0; endmodule
