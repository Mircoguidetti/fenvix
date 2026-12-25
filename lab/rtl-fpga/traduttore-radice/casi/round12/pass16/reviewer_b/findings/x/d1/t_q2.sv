module t_q2(input [2:0] a0, input signed [16:0] a1, input [6:0] d, output logic [31:0] y); assign y = a1 / d; endmodule //S a0=7,a1=128975,d=111 //O y //W 1161 =0x489
