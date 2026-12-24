module q3(input clk, input [2:0] n, input [7:0] d, output reg [7:0] c);
  integer i; wire [7:0] w = c + 1;
  always @(posedge clk) for (i=0; i<n; i=i+1) c <= w;
endmodule
