module t_constv(input clk, input [7:0] a, output logic [7:0] o); const logic [7:0] K = 8'h3c; always_ff @(posedge clk) o <= a ^ K; endmodule
