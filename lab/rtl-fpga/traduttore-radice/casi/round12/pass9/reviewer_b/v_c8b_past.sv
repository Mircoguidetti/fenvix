module t(input clk, input [7:0] a, input [2:0] i, output reg y, output reg [1:0] z);
  wire b = a[i]; always @(posedge clk) begin y <= $past(b); z <= {$rose(b), $stable(b)}; end
endmodule
