module h02(input clk, input set, clr, input [7:0] a, b, output logic [7:0] q, qq);
 always @(posedge clk) begin q <= q + a; qq <= q ^ a; end
 always @(posedge clk) begin if (set) qq <= b; if (clr) q <= 0; end
endmodule
