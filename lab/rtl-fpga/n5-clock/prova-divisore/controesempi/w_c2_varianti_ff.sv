module s #(parameter P = 0) (input clk, input [3:0] x, output [3:0] y);
  logic [3:0] t;
  if (P) begin : gf
    always_ff @(posedge clk) if (x[0]) t <= 4'd4;
  end else begin : ga
    always @(posedge clk) if (x[1]) t <= 4'd6;
  end
  assign y = t;
endmodule
module q(input clk, input [3:0] x, output [3:0] o0, output [3:0] o1);
  s #(.P(0)) u0(.clk(clk), .x(x), .y(o0));
  s #(.P(1)) u1(.clk(clk), .x(x), .y(o1));
endmodule
