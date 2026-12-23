module sub #(parameter W=1)(input en, output reg [3:0] y);
  always @(*) y = {{(W-1){en}}, 1'b1};
endmodule
module w(input clk, input en, output reg [3:0] q1, output reg [3:0] q4);
  wire [3:0] a, b;
  sub #(1) u1(.en(en), .y(a));
  sub #(4) u4(.en(en), .y(b));
  always @(posedge clk) begin q1 <= a; q4 <= b; end
endmodule
