module w_34(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [64:0] q0, output reg [63:0] q1, output reg signed [96:0] q2, output reg signed [96:0] q3);
  always @(posedge clk) q0 <= (((f * -3) ^ (40'h82c4246c57 + g)) >>> 6);
  always @(posedge clk) q1 <= (((~|e) >> b) + ((d ? d : d) & (b[4:0] % g)));
  always @(posedge clk) q2 <= (((~&i) - (b << b)) * ((&(c)) <<< b));
  always @(posedge clk) q3 <= ($unsigned(d) + (&f));
endmodule
