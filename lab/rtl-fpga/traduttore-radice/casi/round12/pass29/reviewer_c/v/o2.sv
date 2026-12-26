module o2(input clk, input [2:0] n, input c, input [7:0] d, output logic [3:0][1:0][7:0] v);
 initial v = '0;
 always_ff @(posedge clk) v[n][c] <= d;
endmodule
