module q(input clk, input [3:0] x, output [3:0] o0, output reg [3:0] o1);
  reg [3:0] u; wire [3:0] w; wire [3:0] p; assign p[1:0] = x[1:0];
  always @(posedge clk) o1 <= x ^ u ^ w ^ p;
  assign o0 = u | w | p;
endmodule
