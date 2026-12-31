module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) begin y <= a; assert (a < 200) else $warning("big"); end
endmodule
