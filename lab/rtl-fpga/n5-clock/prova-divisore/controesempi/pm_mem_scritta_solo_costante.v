module q(input clka, input we, input [3:0] x, input [3:0] r, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] B [0:15];
  always @(posedge clka) if (we) B[x] <= 8'd5;
  assign o0 = B[r];
  assign o1 = 8'd0;
endmodule
