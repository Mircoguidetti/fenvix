module w_27(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [0:0] q0, output reg signed [63:0] q1, output reg [32:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= ((~^c) || {3{a}});
  always @(posedge clk) q1 <= ((~((a <<< {a,i}))) == ((h < e) | (~&i)));
  always @(posedge clk) q2 <= (-70'sh23bde0acfd01a65df3);
  always @(posedge clk) q3 <= (((g >= f) % (-(b[3:3]))) <= ((i * c[9:3]) != (-1 >>> b)));
endmodule
