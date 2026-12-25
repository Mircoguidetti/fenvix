module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic r; initial begin r = 0; r = #3 1'b1; end always_ff @(posedge clk) if (!r) o <= 8'h77; else o<=d; endmodule
