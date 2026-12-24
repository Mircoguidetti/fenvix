//C clk=2
module case_32101674(input clk, input [3:0] a, b, c, output [7:0] o);
 logic [3:0] q1, t2; always_comb begin q1 = {4{(^b)}}; t2 = ((c | b) + 4'd0); begin : blk3 q1 = 4'd0; if (b[2]) begin if (q1[1]) begin q1 = 4'd8; disable blk3; end q1[3] = (c == 12); begin : blk4 if ((q1 < a)) begin q1 = t2; end else begin t2 = t2; end end end t2 = 4'd15; end for (int i5 = 0; i5 < 2; i5++) begin t2[2] = (^q1); q1[i5 % 4] = t2[2]; if (c[3]) break; end for (int i6 = 0; i6 < 4; i6++) begin begin : blk7 t2[i6 % 4] = !q1[1]; q1[3] = t2[2]; if (t2[1]) begin q1 = (4'd15 + (b ^ c)); continue; end end end q1[3] = !b[1]; end
 assign o = {q1, t2};
endmodule
