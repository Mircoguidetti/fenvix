module t_bs1(input clk, input [2:0] i, input [3:0] d, output logic [7:0] v); initial v = 0; always_ff @(posedge clk) v[i -: 4] <= d; endmodule //S clk=0,i=1,d=15;clk=1 //O v //W 0 3
