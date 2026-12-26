
module t_cs(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) case (d[1:0]) 0: m[i+1] <= d; 1: m[i] <= d; default: ; endcase endmodule
