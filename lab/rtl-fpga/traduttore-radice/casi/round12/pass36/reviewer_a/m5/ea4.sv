module ea4(input logic clk, input logic [47:0] d, input logic [5:0] s, output logic [15:0] q); always_ff @(posedge clk) q<=d[s +: 16]; endmodule
