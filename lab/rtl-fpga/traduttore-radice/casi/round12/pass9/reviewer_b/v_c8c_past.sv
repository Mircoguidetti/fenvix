module t(input clk, input [7:0] a, input [2:0] i, output reg [7:0] y, output reg z);
  reg [7:0] m[8]; always @(posedge clk) begin m[i] <= a; y <= $past(m[i]); z <= $past(a, 2) > a; end
endmodule
