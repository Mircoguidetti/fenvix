module v5(input clk, input [7:0] d, output reg [7:0] q, output reg busy);
  integer i;
  always @(posedge clk) begin
    i = 0;
    busy <= |d;
    while (i < 8) begin
      q[i] <= q[(i+7)%8] ^ d[i];
      i = i + 1;
    end
  end
endmodule
