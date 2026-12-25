module ya1(input clk, input [2:0] i, input [7:0] d, input we, input [31:0] a, b, output logic [63:0] rd);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign rd = {a * b, 32'(m[i])};
endmodule
