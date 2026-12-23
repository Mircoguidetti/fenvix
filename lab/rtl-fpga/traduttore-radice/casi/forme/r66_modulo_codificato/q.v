module q(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1;
  k__x u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  k___05Fx u1(.clka(clka), .x(a[7:4]), .y(y1));
  assign o0 = {y1, y0};
  assign o1 = a;
endmodule
module k__x(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] k;
  always @(posedge clka) if (we) k <= 4'd6;
  assign y = k;
endmodule
module k___05Fx(input clka, input [3:0] x, output [3:0] y);
  reg [3:0] k = 4'd0;
  always @(posedge clka) k <= x;
  assign y = k;
endmodule
