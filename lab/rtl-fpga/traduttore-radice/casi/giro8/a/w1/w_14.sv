module w_14(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg [64:0] q1, output reg signed [7:0] q2, output reg [32:0] q3);
  always @(posedge clk) q0 <= e;
  always @(posedge clk) q1 <= (((!($signed(g))) + (70'h13196ff32ae3fd08b5 >= h)) - (($signed(e) ? d : c) & {4{c}}));
  always @(posedge clk) q2 <= (((g ^ $unsigned(g)) & i) % ((e + 32'd5) ~^ (a - h)));
  always @(posedge clk) q3 <= ((($signed(f) % e[59:2]) | (~&b)) != a);
endmodule
