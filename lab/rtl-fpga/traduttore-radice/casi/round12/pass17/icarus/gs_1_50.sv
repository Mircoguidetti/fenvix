module pp #(parameter signed P = 1)(input [3:0] x, output [23:0] y); assign y = x + P; endmodule
module sub(input [6:0] x, output [11:0] y); assign y = x; endmodule
module gs_1_50(input clk, input [3:0] a, input [6:0] b, input signed [3:0] s, input signed [6:0] t, input [1:0] c, input [11:0] e, output reg [23:0] o);
  integer i; reg signed [4:0] q; reg signed [6:0] z;
  task k(input signed [3:0] x, output signed [11:0] y); y = x; endtask
  always @(posedge clk) begin q = 0; z = 0; o = 0; k(-((e << a[1:0])), o); o = o ^ q ^ z; end
endmodule
