module r1(input logic clk, we, input logic [31:0] a, b, input logic [7:0] d, output logic [7:0] q);
 logic [7:0] l; always_latch if (!clk && we) l = d; always_ff @(negedge clk) q <= l ^ {8{a == b}}; endmodule
