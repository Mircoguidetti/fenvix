module w_20(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg signed [0:0] q1, output reg signed [63:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= (((g || $signed(f)) | (e * d)) > ({2{c}} >>> f));
  always @(posedge clk) q1 <= ({a, b} ~^ ((d + e) && (g | c)));
  always @(posedge clk) q2 <= (!f);
  always @(posedge clk) q3 <= (((i[2:2] >= a) % (f ? d : a)) && ((h ? 7 : h) % (~|(f))));
endmodule
