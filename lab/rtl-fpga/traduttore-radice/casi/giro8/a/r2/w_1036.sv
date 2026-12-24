module w_1036(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [63:0] q0, output reg [139:0] q1, output reg [96:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= ((^((c ~^ g))) - ((d / 8'hae) % (b ^ 1)));
  always @(posedge clk) q1 <= ((($signed(d) % $signed(f)) >>> a) ? {4{b}} : {e, i});
  always @(posedge clk) q2 <= (((h / a) % (i % f)) >>> h);
  always @(posedge clk) q3 <= (((b >>> 40) ? b : i) != ((c * a) % (d - h)));
endmodule
