//C clk=2@0,ck=2@0 rn

module c_hc_0(input clk, input ck, input rn, input en, input f, input [3:0] a, output [11:0] o, output [0:0] p);
logic [3:0] q1 = 4'd6; always @(edge ck) q1 <= a;
logic [3:0] q2; always_ff @(posedge clk or negedge ck or negedge rn) if (!rn) q2 <= 4'd9; else q2 <= (q1 + 4'd1);
logic [3:0] q3; always_latch if (clk) q3 = (q2 + 4'd1);
assign o = {q1, q2, q3}; assign p = {1'b0};
endmodule
