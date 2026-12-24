module l6(input clk, input [3:0] d, input [1:0] i, input rst, output [15:0] o, output reg [3:0] q);
  logic [3:0] m[4];
  always @(posedge clk) begin m[{1'b0,i[0]}] = d; end
  always @(posedge clk) begin m[{1'b1,i[1]}] = d + 1; q <= m[i]; end
  assign o = {m[0],m[1],m[2],m[3]};
endmodule
