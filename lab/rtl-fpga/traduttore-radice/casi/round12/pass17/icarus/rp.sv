module rp(input clk, input [3:0] a, output reg [7:0] o);
  always @(posedge clk) begin o = 0; repeat (a * a) o = o + 3; end
endmodule
