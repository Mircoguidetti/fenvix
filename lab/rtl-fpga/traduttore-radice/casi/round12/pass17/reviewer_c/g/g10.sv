module t(input clk, input [3:0] d, output logic [3:0] o); logic r = 0; always_ff @(posedge clk) r <= 1; always_ff @(posedge clk or negedge r) if (!r) o <= 5; else o <= d; endmodule
