module por(input clk, input rst_n, output reg [3:0] q);
  wire rst = ~rst_n;
  always @(posedge clk or posedge rst) if (rst) q <= 4'd9; else q <= q + 1;
endmodule
