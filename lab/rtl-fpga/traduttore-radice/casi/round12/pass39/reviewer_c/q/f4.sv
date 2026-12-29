// a weight ROM row of 5 words taken from a bus of 20 bytes
module f4(input clk, input [159:0] d, input v, output logic [31:0] w0, w1); always_ff @(posedge clk) if (v) begin w0<=d[31:0]; w1<=d[63:32]; end endmodule
