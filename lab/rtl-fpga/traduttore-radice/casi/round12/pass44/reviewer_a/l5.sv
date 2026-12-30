module s5(input [7:0] m, q, output logic [7:0] y); always @(m) y = m ^ q; endmodule
module l5(input clk, input [7:0] d, output [1:0][7:0] y);
 logic [7:0] r, q; always_ff @(posedge clk) begin r <= d; q <= q + r; end 
 s5 u0(r, q, y[0]); s5 u1(8'h11, q, y[1]);
endmodule
