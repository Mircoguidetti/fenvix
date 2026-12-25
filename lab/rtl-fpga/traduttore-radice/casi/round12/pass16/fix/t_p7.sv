module t_p7(input clk, input en, output logic signed [31:0] o); logic signed [31:0] y; initial y = -1; wire signed [31:0] x = 32'sh80000000; always_ff @(posedge clk) if (en) o <= x / y; endmodule
