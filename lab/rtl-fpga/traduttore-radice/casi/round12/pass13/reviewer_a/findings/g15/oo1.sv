module oo1(input clk, input [7:0] a, output logic [7:0] y); wire v = 0; wire [7:0] k = ~{8{v}}; always @(posedge clk) y <= $past(k) + a; endmodule
