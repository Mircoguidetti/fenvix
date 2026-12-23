module q(input clk, input rst, input we, input [1:0] a, input [1:0] ra, input [7:0] d, output [7:0] o);
  reg [7:0] m [0:3];
  always @(posedge clk or posedge rst) if (rst) begin m[0]<=1; m[1]<=2; m[2]<=3; m[3]<=4; end else if (we) m[a] <= d;
  assign o = m[ra];
endmodule
