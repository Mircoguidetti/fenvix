`define RIGA(x) `__LINE__
module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] k = 8'd0;
  always @(posedge clka) k <= a;
  assign o0 = k;
  assign o1 = `RIGA(
     0);
endmodule
