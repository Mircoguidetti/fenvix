module q(input clka, input we, input [3:0] x, input [3:0] r, input [7:0] a, input [7:0] b, output [7:0] o0, output [7:0] o1);
  reg [3:0] sm [0:2];
  always @(posedge clka) if (we) begin sm[0][1:0] <= a[1:0]; sm[0][3:2] <= b[3:2]; sm[1] <= a[7:4]; end
  assign o0 = {sm[1], sm[0]};
  assign o1 = {4'd0, sm[2]};
endmodule
