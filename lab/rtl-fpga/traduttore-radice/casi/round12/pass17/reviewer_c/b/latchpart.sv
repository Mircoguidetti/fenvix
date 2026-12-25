module t(input [3:0] a, b, input c, output logic [3:0] y);
 always_comb begin if (c) y[1:0] = a[1:0]; y[3:2] = b[1:0]; end
endmodule
