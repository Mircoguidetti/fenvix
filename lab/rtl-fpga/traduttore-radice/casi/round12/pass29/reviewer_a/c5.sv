module c5(input clk, input [7:0] x, input [7:0] y, input d, output reg [250:0] w);
  always @(posedge clk) begin
    w <= '0;
    if ({x, y, x} >= 24'd5) w[8'(x - 8'd5)] <= d;
  end
endmodule
