module pp #(parameter signed P = 1)(input [3:0] x, output [23:0] y); assign y = x + P; endmodule
module sub(input [8:0] x, output [3:0] y); assign y = x; endmodule
module gs_1_181(input clk, input [3:0] a, input [6:0] b, input signed [3:0] s, input signed [6:0] t, input [1:0] c, input [11:0] e, output reg [23:0] o);
  integer i; reg [8:0] q; reg signed [4:0] z;
  task k(inout signed [3:0] y); y = y + 1; endtask
  always @(posedge clk) begin q = 0; z = 0; q = ~((b * c)); k(q); o = q; end
endmodule
