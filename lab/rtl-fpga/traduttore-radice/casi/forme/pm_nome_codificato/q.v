module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  reg [3:0] k__x;
  reg [3:0] k___05Fx = 4'd0;
  always @(posedge clka) begin if (we) k__x <= 4'd6; k___05Fx <= a[3:0]; end
  assign o0 = {k___05Fx, k__x};
  assign o1 = a;
endmodule
