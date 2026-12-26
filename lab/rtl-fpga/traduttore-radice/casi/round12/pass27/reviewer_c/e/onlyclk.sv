module top(input clk, output logic [7:0] y); initial y = 3; always_ff @(posedge clk) y <= y * 5 + 1; endmodule
