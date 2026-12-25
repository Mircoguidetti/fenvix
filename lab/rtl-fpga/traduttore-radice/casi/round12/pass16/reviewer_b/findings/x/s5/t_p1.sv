module t_p1(input a, b, output logic y, output logic [1:0] t); always_comb begin t[1] = a; y = t[0]; t[0] = b; end endmodule //S a=1,b=0;b=1;b=0 //O y,t //W y x(0) 0 1
