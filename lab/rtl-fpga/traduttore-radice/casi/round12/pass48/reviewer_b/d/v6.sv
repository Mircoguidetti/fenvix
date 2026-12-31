// accidental latches, transparent latch pipelines, always @* with partial
module t(input clk, input [2:0] op, input [7:0] a, b, input le, output reg [7:0] y, output reg f, output reg [7:0] l2, output [7:0] m);
  always @* begin case (op) 0: begin y = a+b; f = y[7]; end 1: y = a-b; 2: {f,y} = {1'b0,a}*3; 3,4: y = a & b; endcase end
  reg [7:0] l1; always_latch if (clk) l1 = a ^ y; always_latch if (!clk) l2 <= l1 + 1; assign m = le ? l1 : l2;
endmodule
