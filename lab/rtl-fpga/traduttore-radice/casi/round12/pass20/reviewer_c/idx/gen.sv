
module t_gen(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; for (genvar g=0;g<8;g++) always_ff @(posedge clk) if (i==g) m[g+1] <= d; endmodule
