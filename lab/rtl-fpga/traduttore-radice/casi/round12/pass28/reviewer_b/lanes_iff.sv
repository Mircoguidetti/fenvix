module lanes_iff(input clk, input [7:0] x, input [1:0] c, input a, output logic [15:0] v);
wire [3:0] i = {x[3:0] ^ {c, a, x[4]}};
always_comb begin v[7:0] = 0; if (i > 7) begin end else if (i >= 0) v[i] = a; end
always_comb begin v[15:8] = 1; case (x[3:0]) 8, 9, 10, 11, 12: v[x[3:0]] = c[0]; default: ; endcase end
endmodule
