module t(input clk, input [3:0] a, output reg [3:0] y); parameter string S="fast"; generate if(S=="fast") always @(posedge clk) y<=a; else always @(posedge clk) y<=~a; endgenerate endmodule
