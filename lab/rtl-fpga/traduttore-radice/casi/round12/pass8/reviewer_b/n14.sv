module t(input clk, input [40:0] a, input [95:0] b, output [3:0] y, output [12:0] z);
 assign y={^a[40:3], ^(b&96'hff00ff00ff), ^{a,b}, ^(a>>7)};
 assign z=13'(^b[70:1])+13'(^a[33:0]);
endmodule
