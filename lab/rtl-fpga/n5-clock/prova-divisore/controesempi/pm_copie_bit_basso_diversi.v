module t(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1;
  s #(.B(0)) u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  s #(.B(1)) u1(.clka(clka), .we(we), .x(a[7:4]), .y(y1));
  assign o0 = {y1, y0};
  assign o1 = a;
endmodule
module s #(parameter B = 0)(input clka, input we, input [3:0] x, output [3:0] y);
  reg [B+3:B] sm [0:1];
  always @(posedge clka) if (we) begin sm[0] <= x; sm[1] <= x + 4'd1; end
  assign y = sm[0] ^ sm[1];
endmodule
