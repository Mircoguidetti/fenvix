module os_assert_comb(input clk, input [7:0] a, output logic [7:0] y); always_comb begin y = a; assert (a[1]) else y = ~a; end endmodule
