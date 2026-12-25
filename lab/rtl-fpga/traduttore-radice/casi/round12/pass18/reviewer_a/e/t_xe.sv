module t_xe(input clk, input [7:0] a, output reg [7:0] y, output reg [7:0] z);
  reg [1:0] d = 0; always @(posedge clk) d <= d + 1; wire c4 = d[1]; always @(posedge c4) y <= a; always @(posedge clk) z <= y;
endmodule
