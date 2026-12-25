module t_q3(input [2:0] a0, input signed [16:0] a1, output logic [31:0] y); wire [31:0] v = 32'(a1); assign y = a1 / v[a0 +: 7]; endmodule //S a0=7,a1=128975 //O y //W 0x489
