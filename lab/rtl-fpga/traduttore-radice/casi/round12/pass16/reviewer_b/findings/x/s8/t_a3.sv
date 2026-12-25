module t_a3(input a, b, output logic y); task t; y = a & b; endtask always @* t; endmodule //S a=1,b=0;b=1;a=0;a=1 //O y //W never starts
