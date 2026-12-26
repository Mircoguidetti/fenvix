//C clk=4@0 rn

module case_1627001021(input clk, input rn, input en, input f, input [3:0] a, output [15:0] o, output [1:0] p);
logic [3:0] q1 = 4'd6; always @(edge clk) q1 = (a + 4'd1);
logic [3:0] q2; always @(negedge (f ? clk : clk)) if ((f | f)) q2 <= (q1 + a);
always @(posedge clk) begin : blk4 static logic [3:0] t; static int k; k = k + 1; t = (q2[3] ? q1 : 4'd1) + t; end
logic q5; always @(negedge clk iff f) q5 <= ~q5;
logic [3:0] q6; always_latch if ((f | f)) q6 = ((f ^ en) ? q2 : 4'd15);
assign o = {q1, q2, blk4.t, q6}; assign p = {1'b0, q5};
endmodule
