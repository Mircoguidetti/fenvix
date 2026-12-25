module pp #(parameter [3:0] P = 1)(input [3:0] x, output [23:0] y); assign y = x + P; endmodule
module sub(input signed [8:0] x, output [8:0] y); assign y = x; endmodule
module gs_1_166(input clk, input [3:0] a, input [6:0] b, input signed [3:0] s, input signed [6:0] t, input [1:0] c, input [11:0] e, output reg [23:0] o);
  integer i; reg signed [3:0] q; reg signed [1:0] z;
  task k(input signed [8:0] x, output [4:0] y); y = x; endtask
  always @(posedge clk) begin q = 0; z = 0; o = 0; k(($unsigned(s) >>> s[1:0]), o[9:2]); o = o ^ q ^ z; end
endmodule
