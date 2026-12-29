module d(input c, input d, output reg q); always @(posedge c) q <= d; endmodule
module t(input clk, input a, output [3:0] y); wire [3:0] c; assign c[0] = clk; genvar i; for (i=0;i<4;i=i+1) begin d u(c[i], ~y[i], y[i]); if (i<3) assign c[i+1] = ~y[i]; end endmodule
