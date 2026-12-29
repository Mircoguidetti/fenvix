module t(input clk, input [3:0] a, output reg [3:0] y); event e; always @(posedge clk) if(a[0]) ->e; always @(e) y<=a; endmodule
