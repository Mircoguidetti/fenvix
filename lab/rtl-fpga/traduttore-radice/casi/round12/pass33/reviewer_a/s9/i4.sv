module t(input clk, input [3:0] a, output logic [3:0] y); always_comb case (1'b1) a[3]: y = 1; a[2] & a[1]: y = 2; &a[1:0], ~a[0]: y = 3; endcase endmodule
