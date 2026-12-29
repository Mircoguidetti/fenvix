module f7(input logic clk, input logic [3:0] c, d, output logic [3:0] q); logic [1:0] r; wire g = clk & r[0]; always_ff @(negedge clk) r <= c[1:0]; always_ff @(posedge g iff !r[1]) q <= d; endmodule
