module h9(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] t; always @(a or t) begin t = a + 1; y = t ^ 8'h55; end endmodule
