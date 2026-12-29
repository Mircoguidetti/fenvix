module ea2(input logic clk, input logic [99:0] d, input logic [6:0] s, output logic q); always_ff @(posedge clk) q<=d[s]; endmodule
