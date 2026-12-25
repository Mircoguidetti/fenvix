module oo2(input clk, input [7:0] a, output logic [7:0] y); wire v = 0; wire k = ~v; always @(posedge clk) begin if ($rose(k)) y <= y + 1; else y <= y + a; end endmodule
