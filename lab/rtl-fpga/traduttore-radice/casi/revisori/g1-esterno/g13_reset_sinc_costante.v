module q(input clk, input rst, input [3:0] a, output reg [3:0] o, output reg [3:0] z);
  always @(posedge clk) begin if (rst) o <= 4'd9; z <= a; end
endmodule
