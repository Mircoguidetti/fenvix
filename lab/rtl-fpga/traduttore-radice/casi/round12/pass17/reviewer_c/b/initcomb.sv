module t(input [3:0] a, output logic [3:0] y); logic [3:0] k = 4'd5; always @(a) y = a + k; endmodule
