module q(input clka, input we, input [3:0] x, input [3:0] r, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [7:0] B [0:15];
  always @(posedge clka) begin B[3] <= 8'd9; if (we) B[x] <= a; end
  assign o0 = B[r];
  assign o1 = B[3];
endmodule
