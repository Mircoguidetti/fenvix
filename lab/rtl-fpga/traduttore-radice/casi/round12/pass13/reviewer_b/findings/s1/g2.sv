module g2s #(parameter P=1)(input [7:0] a, output [15:0] o); assign o = {P, 8'hff} >> 4; endmodule
module g2t #(parameter P=1)(input [3:0] a, output [7:0] o, output lt); assign o = (P + a) >> 1; assign lt = P < $signed(a); endmodule
module g2 #(parameter [3:0] TP = 4'd12)(input clk, input [3:0] a, output [15:0] o, output [7:0] p, q, r, output [2:0] l); localparam [3:0] A = 15; localparam B = 4'd15; 
 g2s #(.P(B)) u(.a(a), .o(o)); g2t #(.P(TP)) v(.a(a), .o(p), .lt(l[0])); g2t #(.P(TP + 4'd1)) w(.a(a), .o(q), .lt(l[1])); g2t #(B) x(.a(a), .o(r), .lt(l[2])); endmodule
