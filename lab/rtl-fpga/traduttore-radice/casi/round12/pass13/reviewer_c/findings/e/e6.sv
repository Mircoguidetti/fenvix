module e6(input clk, input [2:0] a, output logic [7:0] y);
  logic [7:0] m [4] = '{1,2,3,4}; initial m[2] <= 9;
  always_ff @(posedge clk) y <= m[a[1:0]];
endmodule
