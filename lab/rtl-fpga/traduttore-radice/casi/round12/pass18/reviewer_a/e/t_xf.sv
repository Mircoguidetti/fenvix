module t_xf(input clk, input [7:0] a, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] t; always @(posedge clk) begin t = a; t = t + 1; y <= t; end always @(posedge clk) z <= t;
endmodule
