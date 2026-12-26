//C clk=2
module l8(input clk, input [3:0] n, input [7:0] d, output logic [5:0] w, output logic [7:0] q);
 logic [7:0] m [6]; always_ff @(posedge clk) case (n) 0, 1, 2, 3, 4, 5: begin w[n] <= d[0]; m[n] <= d; end default: ; endcase assign q = n < 6 ? m[n] : 0;
endmodule
