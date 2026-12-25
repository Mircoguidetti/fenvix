module t_p5(input [3:0] a, b, output logic [3:0] y); logic en; always_comb begin y = 0; if (en) y = a; case (b) 1: en = 1; default: en = 0; endcase end endmodule //S a=5,b=0;b=1;b=0 //O y //W 0 0 5
