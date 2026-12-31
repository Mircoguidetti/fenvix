module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb begin y = a; if (a > 3) begin : blk logic [7:0] t; t = a * 3; y = t; end : blk end
endmodule
