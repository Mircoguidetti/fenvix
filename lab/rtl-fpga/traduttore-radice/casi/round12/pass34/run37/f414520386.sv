//C clk=2@0,ck=6@1 rst_n
module K5 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_414520386(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [23:0] o, output [1:0] p);
logic [2:0][2:0][3:0] t1; wire [2:0] j2 = (en ? a : a);
always_latch if (b[7]) if (j2 < 3 && !en) t1[0][j2][1:0] = 4'({b[2:0], b[7:4]});
always_latch if ((f | a[4])) if (j2 < 3 && !en) t1[1][j2] = 4'((!en ? b : b));
always_latch if ((f | a[3])) if (j2 < 3 && !en) t1[2][j2] = 4'(a);
wire [7:0] w3 = {t1[1][1], t1[2][1]};
wire [7:0] w4 = {4'd0, t1[0][f]};
wire k5; K5 #(3) k5_i(.ck(ck), .an(rst_n), .rn(k5));
logic [7:0] q6; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q6 <= 8'd132; else q6 <= (w4 ^ b);
assign o = {w4, w3, q6}; assign p = {1'b0, k5};
endmodule
