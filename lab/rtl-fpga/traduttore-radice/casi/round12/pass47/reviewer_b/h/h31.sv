module h31(input logic clk, clk2, sel, input logic [7:0] a, output logic [7:0] y); wire c = sel ? clk2 : clk; always_ff @(posedge c) y <= a; endmodule
