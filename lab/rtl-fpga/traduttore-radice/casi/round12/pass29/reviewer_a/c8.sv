module c8(input clk, input [2:0] x, input [7:0] y, input d, input [3:0] e, output reg [7:0] w, output reg [7:0] u);
  always @(posedge clk) if ({x, y, x} >= 14'd4) w[x] <= d;
  always @(posedge clk) w[3:0] <= e;
  always @* begin u[7:4] = '0; if ({x, y, x} >= 14'd4) u[x] = d; end
  always @* u[3:0] = e;
endmodule
