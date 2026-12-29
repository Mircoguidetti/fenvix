module ea5(input logic clk, input logic [255:0] d, input logic [7:0] s, output logic [127:0] q); always_ff @(posedge clk) q<=d[s +: 128]; endmodule
