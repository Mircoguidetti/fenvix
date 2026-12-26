module t(input clk, input a,b, output reg y); always @(posedge clk) begin @(negedge clk); y<=a; end endmodule
