
module t_blk(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) begin m[i+1] = d; m[j] = 0; end endmodule
