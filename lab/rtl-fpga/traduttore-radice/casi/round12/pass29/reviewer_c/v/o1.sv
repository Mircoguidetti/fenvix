module o1(input clk, input [2:0] n, input d, output logic [3:0][3:0] v);
 initial v = '0;
 always_ff @(posedge clk) v[n][1] <= d;
endmodule
