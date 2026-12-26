// s4 through wire
module t(input [7:0] a, b, output logic [7:0] g); wire [7:0] x = a & 8'h0f; always @(x) g = a; endmodule
