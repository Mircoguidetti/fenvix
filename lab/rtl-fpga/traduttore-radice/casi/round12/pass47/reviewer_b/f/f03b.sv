// case with mixed signs and widths, casez with x digits, nested conditional operators, strings as numbers, reductions of sums
module f03b (input signed [3:0] a, input [3:0] b, input signed [7:0] c, input [1:0] s, output reg [3:0] y0, y1, y2, output [7:0] z0, z1, z2, output o0, o1, o2, o3, output [15:0] st, output signed [8:0] w);
  always_comb begin case (a) 4'd15: y0 = 1; -8: y0 = 2; 8'hff: y0 = 3; 7: y0 = 4; default: y0 = 0; endcase
    case (c) -1, 5: y1 = 1; 8'd128: y1 = 2; 16'hff80: y1 = 5; a: y1 = 3; {4'b0, b}: y1 = 4; default: y1 = 9; endcase
    casez ({s, b}) 6'b1?_1??0: y2 = 1; 6'b?1_0???: y2 = 2; {2'b00, 4'b?1?1}: y2 = 3; default: y2 = 4; endcase end
  assign z0 = s[0] ? a : s[1] ? b : c, z1 = s[0] ? a : s[1] ? 4'sd3 : -1, z2 = (a + b) >> 1; assign o0 = ^(a[3:0] + b), o1 = !(b + 4'd1), o2 = (b + 4'd15) && 1, o3 = &{a + b} | (b - 4'd1 > 4'd3);
  assign st = s == 0 ? "ab" : s == 1 ? "a" : "abc"; assign w = c % 7 + (c / -3) + (a ** 2) + (c <<< s);
endmodule
