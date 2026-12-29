module ea3(input logic clk, input logic [99:0] d, input logic [6:0] s, output logic [99:0] q); always_ff @(posedge clk) begin q[s +: 16]<=d[15:0]; end endmodule
