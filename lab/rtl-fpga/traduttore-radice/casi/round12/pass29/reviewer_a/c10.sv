module c10(input clk, input [2:0] x, input [7:0] y, input d, input [3:0] e, output reg [7:0] w);
  always @(posedge clk) begin
    if ({x, y, x} >= 14'd4) w[x] <= d;
  end
  always @(posedge clk) if ({x, y, x} < 14'd4) w[3:0] <= e;
endmodule
