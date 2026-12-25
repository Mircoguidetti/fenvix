module t02(input clk, input [7:0] a, b, output logic [7:0] z);
 always_comb begin : blk z = 0; for (int k = 0; k < 8; k++) begin : in if (a[k]) disable in; z = z + 8'(k); end z = ~z; end
endmodule
