module w_1019(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [96:0] q0, output reg signed [0:0] q1, output reg signed [0:0] q2, output reg [63:0] q3);
  always @(posedge clk) q0 <= ((^((b ^ g))) >>> b);
  always @(posedge clk) q1 <= (((c * $signed(i)) & d) <<< b);
  always @(posedge clk) q2 <= (((b - $signed(f)) << 6) - (40'(a) * f));
  always @(posedge clk) q3 <= (((e + f) ? ($signed(d) - a) : {4{b}}) >>> {a,i});
endmodule
