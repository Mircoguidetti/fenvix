module t_sl1(input clk, input a, output logic y, output logic [3:0] n); always @(a) y = a & clk; always @(posedge clk) n <= n + a; endmodule //S clk=0,a=1;clk=1;a=0;a=1 //O y,n //W y: 0 0 0 1
