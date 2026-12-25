module fa2#(parameter type T = logic [5:0])(input clk, input T a, input [5:0] b, output T y, output T z [2:0], output logic [5:0] q);
 T s [0:3]; always_ff @(posedge clk) begin s[0:1] <= '{a, b}; s[2:3] <= s[0:1]; q <= s[3]; end
 assign z[2:1] = '{s[1], s[2]}; assign z[0] = s[0]; let mx(p, r) = (p > r) ? p : r; assign y = mx(a, b);
endmodule
