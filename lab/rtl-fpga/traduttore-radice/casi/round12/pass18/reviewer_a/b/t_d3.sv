module t_d3(input clk, input [7:0] a, b, input s, output reg [7:0] y, z);
  localparam D = 1;
  always @(posedge clk) y <= #D a; always @(posedge clk) z <= #D y;
endmodule
