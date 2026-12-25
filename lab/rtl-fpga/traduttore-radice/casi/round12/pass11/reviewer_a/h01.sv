module h01(input clk, input set, clr, input [7:0] a, b, output logic [7:0] q, q_1);
 always @(posedge clk) begin q <= q + a; q_1 <= q ^ a; end
 always @(posedge clk) begin if (set) q_1 <= b; if (clr) q <= 0; end
endmodule
