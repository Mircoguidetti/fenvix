module q(input clk, input rst, input we, input [3:0] x, output reg [3:0] o);
  always @(posedge clk or posedge rst) if (rst) o <= 4'd5; else if (we) o <= x;
endmodule
