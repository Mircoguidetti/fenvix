
module t_ini(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; initial for (int k=0;k<8;k++) m[k+1] = k; always_ff @(posedge clk) m[i] <= d; endmodule
