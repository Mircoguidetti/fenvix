module t_bs2(input clk, input [2:0] i, input [3:0] d, output logic [7:4] v); initial v = 0; always_ff @(posedge clk) v[i] <= d[0]; endmodule //S clk=0,i=2,d=15;clk=1;clk=0,i=5;clk=1 //O v //W 0 0 0 2
