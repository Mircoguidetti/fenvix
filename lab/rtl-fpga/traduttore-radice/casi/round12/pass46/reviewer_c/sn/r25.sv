module r25(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] t = a; always_ff @(posedge clk) y <= t; endmodule
