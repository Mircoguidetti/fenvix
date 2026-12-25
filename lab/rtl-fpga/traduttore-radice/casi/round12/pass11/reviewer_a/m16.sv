module m16(input clk, input c, input [7:0] a, b, output logic [7:0] y); always_comb y = (a + 8'd0) / a; endmodule
