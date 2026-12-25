module t_xa(input clk, input [2:0] a, output reg [7:0] y, z, w);
  reg [7:0] r [0:5]; integer i; always @(posedge clk) begin r[a] <= a; for (i = 0; i < 5; i = i + 1) r[i+1] <= r[i]; y <= r[5]; end
endmodule
