module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic r; initial r <= #3 1'b1; always_ff @(posedge clk) if (!r) o <= 8'h77; else o<=d; endmodule
