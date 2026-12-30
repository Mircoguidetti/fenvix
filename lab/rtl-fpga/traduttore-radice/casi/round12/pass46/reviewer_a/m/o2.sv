module o2(input clk, input we, input [3:0] i, j, input [7:0] a, output logic [7:0] q, output logic [8:0] s);
 logic [7:0] m [10]; always_ff @(posedge clk) begin if (we) m[i] <= a; q <= m[j]; s <= m[j] + m[i]; end
endmodule
