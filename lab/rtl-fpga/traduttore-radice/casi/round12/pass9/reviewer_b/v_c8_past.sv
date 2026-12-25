module t(input clk, input [7:0] a, input [2:0] i, output reg y, output reg [1:0] z);
  always @(posedge clk) begin y <= $past(a[i]); z <= {$rose(a[i]), $stable(a[i])}; end
endmodule
