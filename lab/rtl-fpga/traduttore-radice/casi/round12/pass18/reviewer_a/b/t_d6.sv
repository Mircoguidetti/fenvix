module t_d6(input clk, input [7:0] a, b, input s, output reg [7:0] y);
  task t(input [7:0] v); y <= #1 v; endtask
  always @(posedge clk) begin t(a); if (s) y <= b; end
endmodule
