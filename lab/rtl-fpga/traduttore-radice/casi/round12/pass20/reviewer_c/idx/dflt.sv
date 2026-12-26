
module t_dflt(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) if (d[0]) m[i+1] <= d; else m <= '{default: 0}; endmodule
