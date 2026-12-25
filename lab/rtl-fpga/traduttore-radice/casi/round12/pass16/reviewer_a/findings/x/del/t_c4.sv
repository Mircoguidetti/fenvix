module t_c4(input clk, input a, b, output reg y, output reg z); always @(posedge clk) begin y <= a; @(posedge clk); z <= b; end endmodule
