module ua6(input clk, input [2:0] i, j, input we, input [15:0] d, input [31:0] e, output logic [31:0] y, z);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = 32'({e, 32'(m[i] - m[j])} >> 9); assign z = 32'({32'(m[i] - m[j]), e} >> 41);
endmodule
