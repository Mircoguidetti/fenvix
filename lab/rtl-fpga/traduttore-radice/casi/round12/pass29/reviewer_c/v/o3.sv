module o3(input clk, input [2:0] n, input [3:0] d, output logic [3:0][3:0] v);
 initial v = '0;
 always_ff @(posedge clk) v[n] <= d;
endmodule
