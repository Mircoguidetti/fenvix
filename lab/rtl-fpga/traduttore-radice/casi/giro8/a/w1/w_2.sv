module w_2(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg signed [139:0] q1, output reg signed [139:0] q2, output reg [64:0] q3);
  always @(posedge clk) q0 <= ((($signed(b) && f) % (b + h)) ? ((f * g) * ($signed(b) ^ c)) : {b, i});
  always @(posedge clk) q1 <= ((($signed(b) <= -3) ? (g | b) : ($signed(g) ~^ c)) ? (($signed(i) - d) >>> 40) : ({c, g} <<< a));
  always @(posedge clk) q2 <= a;
  always @(posedge clk) q3 <= (((i <<< f) >>> h) ? {a, g} : ((f - 8'sh9e) / (d ~^ e)));
endmodule
