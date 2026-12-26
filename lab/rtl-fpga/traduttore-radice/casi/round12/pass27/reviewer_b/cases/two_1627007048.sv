//C clk=4@1,ck=6@2 rn

module case_1627007048(input clk, input ck, input rn, input en, input f, input [3:0] a, output [15:0] o, output [0:0] p);
logic [3:0] q1; always_latch if (ck) q1 = (a + 4'd1);
wire [3:0] cv3 = {ck, clk, (en ^ en), ~clk};
struct packed {logic c; logic [2:0] n;} q2; always @(posedge cv3[0]) begin q2.n = q2.n + 3'd1; q2.c = q2.n[2]; end
logic [3:0] q4; always_latch if (q1[2]) q4 = a;
always @(posedge q2.c) begin : blk6 logic [3:0] t; t = (!en ? a : 4'd4) + t; end
assign o = {q1, q2, q4, blk6.t}; assign p = {1'b0};
endmodule
