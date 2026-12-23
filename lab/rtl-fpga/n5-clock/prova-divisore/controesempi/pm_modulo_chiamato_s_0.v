module t(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1, y2;
  s #(.N(2)) u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  s #(.N(3)) u1(.clka(clka), .we(we), .x(a[7:4]), .y(y1));
  s_0 u2(.clka(clka), .x(a[3:0]), .y(y2));
  assign o0 = {y1, y0};
  assign o1 = {4'd0, y2};
endmodule
module s_0(input clka, input [3:0] x, output [3:0] y);
  reg [3:0] k = 4'd0;
  always @(posedge clka) k <= x;
  assign y = k;
endmodule
module s #(parameter N = 3)(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] k;
  always @(posedge clka) if (we) k <= (N > 2) ? 4'd5 : x;
  assign y = k;
endmodule
