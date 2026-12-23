module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  localparam integer N = $bits(`__FILE__) / 8;
  reg [7:0] k = 8'd0;
  always @(posedge clka) k <= a;
  assign o0 = N;
  assign o1 = k;
endmodule
