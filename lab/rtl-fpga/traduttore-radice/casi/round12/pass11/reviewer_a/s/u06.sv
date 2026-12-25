module u06(input clk, input [2:0] a, input [7:0] d, input we, output logic [7:0] q0, q1, output logic [63:0] flat);
 logic [7:0] m [8]; initial begin foreach (m[i]) m[i] = 8'(i * 17); end
 always @(posedge clk) begin if (we) m[a] <= d; q0 <= m[a]; end
 always @(posedge clk) begin q1 <= we ? d : m[a ^ 3'd1]; end
 for (genvar g = 0; g < 8; g++) assign flat[g*8 +: 8] = m[g];
endmodule
