module h12(input logic clk, input logic [7:0] a [3:0], output logic [7:0] y [0:3], output logic [9:0] s); always_ff @(posedge clk) y <= a; always_comb s = a.sum() with (10'(item)); endmodule
