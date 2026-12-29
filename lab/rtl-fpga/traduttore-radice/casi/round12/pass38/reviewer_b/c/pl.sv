module pl(input clk, input [1:0] a, input [2:0] wa, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [0:7]; integer k; initial for (k = 0; k < 8; k = k + 1) m[k] = 0;
 always_ff @(posedge clk) begin m[a + 4'd9] <= d; o <= m[wa]; end
endmodule
