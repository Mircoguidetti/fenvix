module t(input clk, input [3:0] a, output logic [3:0] y); initial y = 4; initial y = y + 3; always_ff @(posedge clk) y <= y + a; endmodule
