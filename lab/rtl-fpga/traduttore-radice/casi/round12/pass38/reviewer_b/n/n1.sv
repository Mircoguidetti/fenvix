module n1(input clk, input [3:0] i, input [7:0] d, input we, input [2:0] wa, output logic [7:0] o);
 logic [7:0] m [0:7];
 always_ff @(posedge clk) begin if (we) m[wa] <= d; o <= m[$signed(i) < 8 ? i : 4'd0]; end
endmodule
