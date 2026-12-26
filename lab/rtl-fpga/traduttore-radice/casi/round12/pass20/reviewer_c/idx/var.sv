
module t_var(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] o); logic [7:0] m [8]; assign o = m[j]; always_ff @(posedge clk) begin automatic int k = i + 1; m[k] <= d; end endmodule
