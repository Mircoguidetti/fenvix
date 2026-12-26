module n3(input clk, input we, input [7:0] a, input d, output reg [10:1] y);
  always_ff @(posedge clk) if (we) y[a[3:0]] <= d;
endmodule
