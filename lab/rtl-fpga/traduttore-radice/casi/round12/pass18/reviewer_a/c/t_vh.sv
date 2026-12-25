module t_vh(input clk, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk) begin : o integer i; y = 0; for (i = 0; i < 8; i = i + 1) begin : c if (a[i]) disable c; if (i == 6) disable o; y = y + 1; end z <= y; end
endmodule
