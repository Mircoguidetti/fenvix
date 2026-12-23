module t(input clka, input we, input [7:0] a, output [7:0] o0, output [7:0] o1);
  wire [3:0] y0, y1;
  s #(.B(0)) u0(.clka(clka), .we(we), .x(a[3:0]), .y(y0));
  s #(.B(2)) u1(.clka(clka), .we(we), .x(a[7:4]), .y(y1));
  assign o0 = {y1, y0};
  assign o1 = a;
endmodule
module s #(parameter B = 0)(input clka, input we, input [3:0] x, output [3:0] y);
  reg [3:0] sm [B:B+1];
  always @(posedge clka) if (we) begin sm[B] <= x; sm[B+1] <= x + 4'd1; end
  assign y = sm[B] ^ sm[B+1];
endmodule
