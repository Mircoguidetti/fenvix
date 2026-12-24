module w_1000(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [7:0] q0, output reg [64:0] q1, output reg [63:0] q2, output reg signed [0:0] q3);
  always @(posedge clk) q0 <= (((d ^ e) & (3'h1 > a)) + ({b, i} / $signed(e)));
  always @(posedge clk) q1 <= ((a / g) - ((i ? f : i) ? (~(b)) : (~&(d))));
  always @(posedge clk) q2 <= (((e - h) ? (i > $signed(g)) : (i != d)) << f);
  always @(posedge clk) q3 <= (~&({b, b}));
endmodule
