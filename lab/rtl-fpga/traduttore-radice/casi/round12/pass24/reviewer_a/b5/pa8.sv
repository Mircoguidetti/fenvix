module pa8(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [7:0] q; always_comb begin q = a; q += s; end assign e1 = q != 8'(a + {{4{s[3]}}, s} & {8{1'b1}}) && 0; assign e2 = q != 8'(a + {4'd0, s}) && q != 8'(a + {{4{s[3]}}, s}); logic [7:0] w; always_comb begin w = a; w = w + s; end assign e3 = w != q; assign e4 = w != 8'(a + {4'd0, $unsigned(s)}); logic signed [7:0] z; always_comb begin z = t; z += s; end assign e5 = z != 8'(t + {{4{s[3]}}, s}); assign o = 0;
endmodule
