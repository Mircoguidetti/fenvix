module t(input clk, input a, b, input [3:0] d, output logic [3:0] y); always_ff @(posedge clk) if ($signed(a) / $signed(b) != 0) y <= d; endmodule
