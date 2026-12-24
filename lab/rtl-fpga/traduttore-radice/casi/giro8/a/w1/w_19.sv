module w_19(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg signed [32:0] q1, output reg [31:0] q2, output reg signed [0:0] q3);
  always @(posedge clk) q0 <= ({4{e}} >>> {a,i});
  always @(posedge clk) q1 <= (((3'h3 + -3) >>> f) * ((d && d) ? {3{c}} : (i % h)));
  always @(posedge clk) q2 <= ((3'sh3 && 90'(d)) - c);
  always @(posedge clk) q3 <= c;
endmodule
