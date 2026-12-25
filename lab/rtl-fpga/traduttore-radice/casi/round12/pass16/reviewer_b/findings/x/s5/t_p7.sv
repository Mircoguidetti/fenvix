module t_p7(input [3:0] a, b, output logic [3:0] y); logic [3:0] n, k; always_comb begin k = a; y = k ^ n; end always_comb n = b; endmodule //S a=5,b=0;b=1 //O y //W 5 4
