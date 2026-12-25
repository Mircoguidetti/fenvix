module t_cs1(input [3:0] a, input [4:0] b, output logic [1:0] y); always_comb case (a + 4'd1) b: y = 1; 5'd16: y = 2; default: y = 0; endcase endmodule //S a=15,b=0;a=15,b=16;a=3,b=4 //O y //W 2 1 1
