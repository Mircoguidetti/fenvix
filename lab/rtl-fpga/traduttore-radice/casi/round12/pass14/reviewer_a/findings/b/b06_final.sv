module t(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= q+d; final $display("%d",q); endmodule
