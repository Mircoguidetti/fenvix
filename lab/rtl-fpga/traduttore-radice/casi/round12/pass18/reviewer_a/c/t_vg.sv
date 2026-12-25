module t_vg(input clk, input [7:0] a, output reg [7:0] y, z);
  reg [2:0] i; always @(posedge clk) begin y = 0; for (i = 0; i < 7; i = i + 1) if (a[i]) y = i; z <= i; end
endmodule
