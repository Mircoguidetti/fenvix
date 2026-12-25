module n3(input clk, input [7:0] a, b, output logic [7:0] y, output logic [7:0] z);
 logic [7:0] \q_1 ; logic [7:0] q_2_1; logic [7:0] q; logic [7:0] \q.x ;
 always @(posedge clk) begin q <= a; \q_1 <= q; \q.x <= q + 1; end
 always @(posedge clk) begin if (b[0]) q <= b; q_2_1 = b; if (b[1]) \q_1 <= a; end
 assign y = q ^ \q_1 ; assign z = q_2_1 ^ \q.x ;
endmodule
