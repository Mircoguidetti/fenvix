module t_cb(input clk, input a, b, output reg y); always @(posedge clk) begin y = a; y <= #0 b; end endmodule
