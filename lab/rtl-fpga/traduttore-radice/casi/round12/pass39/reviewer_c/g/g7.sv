// split memory-like 64 words with wire word 0 fixed 0? write index guarded so overlaps -> variable: stop allowed; here generate per word
module g7(input clk, input we, input [4:0] wa, ra, rb, input [31:0] d, output [31:0] qa, qb);
 logic [31:0] x [0:31]; assign x[0]='0; for (genvar i=1;i<32;i++) always_ff @(posedge clk) if (we && wa==i) x[i]<=d; assign qa=x[ra], qb=x[rb];
endmodule
