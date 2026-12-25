module t_u2(input signed [7:0] a, output logic c); always_comb case (a) inside [8'h20:8'h90]: c = 1; default: c = 0; endcase endmodule //S a=144;a=64;a=16;a=250 //O c //W 1 1 0 0
