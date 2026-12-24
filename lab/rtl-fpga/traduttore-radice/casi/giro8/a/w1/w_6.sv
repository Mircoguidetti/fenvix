module w_6(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg signed [64:0] q1, output reg signed [7:0] q2, output reg [31:0] q3);
  always @(posedge clk) q0 <= (((32'd5 * g) & (a | $signed(h))) - ((c / d[61:52]) ? (f + 3'h3) : (32'd5 - a)));
  always @(posedge clk) q1 <= ({3{e}} + ((a / $signed(d)) & (g % 8'shae)));
  always @(posedge clk) q2 <= ((b[1:0] - (b < a)) ? ((&b) != (|h)) : ((h ^ i) + (i | c[27:27])));
  always @(posedge clk) q3 <= (((a ~^ e) ^ (a / b)) > (i[2:1] && (h ^ i)));
endmodule
