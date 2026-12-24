module w_33(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [31:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg signed [63:0] q3);
  always @(posedge clk) q0 <= ((~&f) - ((a != b) - ($unsigned(b) + $unsigned(i))));
  always @(posedge clk) q1 <= h;
  always @(posedge clk) q2 <= (((f >>> {a,i}) ~^ (f >> f)) | 90'((b >>> 40)));
  always @(posedge clk) q3 <= ((($signed(h) - b) ^ (~(h))) ~^ (($unsigned(h) - a) + (g * e)));
endmodule
