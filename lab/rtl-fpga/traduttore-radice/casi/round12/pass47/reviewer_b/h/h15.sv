module h15(input logic clk, input logic [7:0] a, output logic [7:0] y); event e; always_ff @(posedge clk) y <= a; always @(y) -> e; endmodule
