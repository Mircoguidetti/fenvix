module p12(input clk, input [1:0] a, input [2:0] wa, input [7:0] d, output logic [7:0] o);
 localparam logic [3:0] P [2:5] = '{1, 1, 1, 9};
 logic [7:0] m [0:7];
 always_ff @(posedge clk) begin m[a + P[5]] <= d; o <= m[wa]; end
endmodule
