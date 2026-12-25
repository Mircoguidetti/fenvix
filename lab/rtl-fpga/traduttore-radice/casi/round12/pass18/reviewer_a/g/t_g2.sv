module t_g2(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) case (m) 0: v = 3; 1: v = 5; default: v = 9; endcase always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
