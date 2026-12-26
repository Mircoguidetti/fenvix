module read_guarded(input clk, input [6:0] p, input [99:0] q, output logic [7:0] y);
always_comb begin y = 0; if (p <= 92) y = q[p +: 8]; end
endmodule
