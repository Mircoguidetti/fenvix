module t_bs4(input clk, input [2:0] i, input [3:0] d, output logic [0:7] v); initial v = 0; always_ff @(posedge clk) v[i +: 4] <= d; endmodule //S clk=0,i=6,d=6;clk=1 //O v //W 0 1
