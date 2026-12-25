module n1(input clk, input set, clr, input [7:0] a, b, output logic [7:0] q, q_1, q_2, q__v1, output logic [7:0] m_3);
 logic [7:0] m[4]; 
 always @(posedge clk) begin q <= q + a; q_1 <= q ^ a; q_2 = q_1 + 1; q__v1 <= b; end
 always @(posedge clk) begin if (set) q_1 <= b; if (clr) q <= 0; if (set & clr) q__v1 <= a; end
 always @(posedge clk) begin m[a[1:0]] <= b; m_3 <= m[b[1:0]] ^ q_2; end
endmodule
