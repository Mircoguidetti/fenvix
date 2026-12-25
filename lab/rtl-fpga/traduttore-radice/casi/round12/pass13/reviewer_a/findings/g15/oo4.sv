module oo4(input clk, input [7:0] a, output logic [7:0] y); wire v = 0; wire k = ~v; logic [7:0] c; always_latch if (k) c = a; always @(posedge clk) begin y <= c; end endmodule
