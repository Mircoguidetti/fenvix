module unbased(input clk, input [2:0] s, input [69:0] a, output [69:0] o, output [7:0] p, output q, output [7:0] r);
  assign o = s[0] ? '1 : a; assign p = s == '1 ? '0 : 'h5; assign q = a == '1; assign r = '1 >> s;
endmodule
