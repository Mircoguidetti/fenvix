
module t_cc(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) m[{1'b0, i} + 4'd1] <= d; endmodule
