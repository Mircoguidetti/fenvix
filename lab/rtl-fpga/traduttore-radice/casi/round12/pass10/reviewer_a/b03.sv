module b03(input clk, input [2:0] a, output reg signed [31:0] t);
  reg signed [31:0] x;
  always @(posedge clk) begin
    x = 32'sh80000000;
    for (int i = 0; i < 4; i = i + 1) begin
      if (a[0]) t <= x / (i - 32'sd2);
      if (a[1] && i == 1) t <= x / (i - 32'sd2);
    end
  end
endmodule
