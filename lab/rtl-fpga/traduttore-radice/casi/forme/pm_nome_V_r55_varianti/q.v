module t(input clk, input a, input [7:0] x, output [7:0] y);
  wire [3:0] y0, y1;
  s #(.N(2)) u0(.clk(clk), .x(x[3:0]), .a(a), .y(y0));
  s #(.N(3)) u1(.clk(clk), .x(x[3:0]), .a(a), .y(y1));
  assign y = {y1, y0};
endmodule
module s #(parameter N = 3)(input clk, input [3:0] x, input a, output [3:0] y);
  reg [3:0] __Vsm [0:N-1];
  always @(posedge clk) if (a) begin __Vsm[0] <= x; __Vsm[1] <= x + 4'd1; __Vsm[N-1] <= (N > 2) ? 4'd5 : x; end
  assign y = __Vsm[N-1] ^ __Vsm[0];
endmodule
