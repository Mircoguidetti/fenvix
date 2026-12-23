module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] h = 4'd6;
  always @(posedge clka) if (we) h[1:0] <= a[1:0];
  always @(posedge clka) if (we) h[3:2] <= a[3:2];
  assign o0 = {4'd0, h};
  assign o1 = a;
endmodule
