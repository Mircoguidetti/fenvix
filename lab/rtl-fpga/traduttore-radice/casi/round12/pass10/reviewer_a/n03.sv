// a child whose divisor is tied to 4 where it is used: no value is divided by itself here
module scale(input clk, input [15:0] v, input [7:0] by, output reg [15:0] q);
  always @(posedge clk)
    q <= v / by;
endmodule
module n03(input clk, input [15:0] v, output [15:0] q);
  scale u(.clk(clk), .v(v), .by(8'd4), .q(q));
endmodule
