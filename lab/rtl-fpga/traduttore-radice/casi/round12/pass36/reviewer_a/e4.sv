module e4(input logic clk, we, input logic [31:0] a, b, input logic [7:0] d1, d2, output logic [7:0] q);
 logic [7:0] l; always_latch if (!clk && we) l = (a ^ {b[15:0],b[31:16]}) == 32'h9e4779b9 ? d1 : d2;
 always_ff @(negedge clk) q <= l; endmodule
