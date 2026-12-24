module w_1018(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [63:0] q0, output reg [139:0] q1, output reg signed [7:0] q2, output reg [64:0] q3);
  always @(posedge clk) q0 <= (^(((a && e) & ($unsigned(d) >>> h))));
  always @(posedge clk) q1 <= (($unsigned(f) - (g >>> h)) - ((f >>> i) - (h % -1)));
  always @(posedge clk) q2 <= ({2{b}} + ({3{b}} >>> {a,i}));
  always @(posedge clk) q3 <= (((b % b) * {2{b}}) ~^ e);
endmodule
