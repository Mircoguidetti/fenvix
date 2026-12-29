module e3(input logic clk, we, input logic [31:0] a, b, input logic [7:0] d1, d2, output logic [7:0] q);
 logic [7:0] l; always_latch if (!clk && we) l = a == b ? d1 : d2;
 always_ff @(negedge clk) q <= l; endmodule
