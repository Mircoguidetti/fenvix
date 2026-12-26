module n2(input clk, input we, input [3:0] a, input d, output reg [10:1] y);
  always_ff @(posedge clk) if (we) y[a] <= d;
endmodule
