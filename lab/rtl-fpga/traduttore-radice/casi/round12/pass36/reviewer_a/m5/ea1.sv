module ea1(input logic clk, input logic [99:0] d, input logic [6:0] s, output logic [15:0] q); always_ff @(posedge clk) q<=d[s +: 16]; endmodule
