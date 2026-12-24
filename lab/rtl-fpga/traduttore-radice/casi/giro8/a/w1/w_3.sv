module w_3(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg signed [96:0] q1, output reg [31:0] q2, output reg [64:0] q3);
  always @(posedge clk) q0 <= (((3'sh7 ~^ b[6:3]) ? (~^(a)) : (b ~^ $signed(e))) << b);
  always @(posedge clk) q1 <= (((~&c) > $unsigned(f)) >> h);
  always @(posedge clk) q2 <= (((b <= $unsigned(h)) > a) ~^ ((~^a) << {a,i}));
  always @(posedge clk) q3 <= (((i % a) || ($signed(b) >>> i)) == ((|(f)) - (-1 + h)));
endmodule
