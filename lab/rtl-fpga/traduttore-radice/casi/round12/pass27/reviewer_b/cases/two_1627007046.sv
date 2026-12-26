//C clk=4@0,ck=6@1 rn

module case_1627007046(input clk, input ck, input rn, input en, input f, input [3:0] a, output [7:0] o, output [1:0] p);
wire [3:0] cv2 = {ck, ck, !en, ~ck};
logic [3:0] q1; always_ff @(posedge cv2[0] or negedge en) if (!en) q1 <= 4'd9; else q1 <= (a[0] ? a : 4'd8);
struct packed {logic c; logic [2:0] n;} q3; always @(posedge ck) begin q3.n <= q3.n + 3'd1; if ((en ^ en)) q3.c <= q3.n[0]; end
logic q4; always_latch if (!ck) q4 = en;
assign o = {q1, q3}; assign p = {1'b0, q4};
endmodule
