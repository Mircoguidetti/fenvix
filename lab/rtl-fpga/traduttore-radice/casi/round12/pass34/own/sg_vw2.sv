module t(input [15:0] a, input signed [3:0] m, input [2:0] n, input c, output logic [15:0] y); logic [15:0] v; always_comb begin v = '0; v[$signed({c,n})] = 1'b1; end assign y = v; endmodule
