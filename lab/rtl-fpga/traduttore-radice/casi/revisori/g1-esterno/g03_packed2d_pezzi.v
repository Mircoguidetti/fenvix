module q(input clk, input we, input [3:0] a, output [7:0] o);
  logic [1:0][3:0] p;
  always @(posedge clk) if (we) p[0] <= a;
  always @(posedge clk) if (we) p[1] <= 4'd6;
  assign o = p;
endmodule
