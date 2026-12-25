module oo7(input clk, input [7:0] a, output logic [7:0] y); wire v = 0; wire k = ~v; initial assert (k) else y = 5; always @(posedge clk) y <= y + a; endmodule
