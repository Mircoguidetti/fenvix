module q2(input clk, input [2:0] n, input [7:0] d, output reg [7:0] c);
  integer i; logic [7:0] w [0:1];
  always_comb begin w[0] = c + 1; w[1] = c ^ d; end
  always @(posedge clk) for (i=0; i<n; i=i+1) c <= w[0] + d;
endmodule
