module qa3(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
logic [7:0] y, z; always_comb begin y = a; case (n) inside 4'b1??0: y = b; [4'd3:4'd5]: y = 1; 4'd9, 4'd11: y = 2; endcase end always_comb begin z = a; if (n[3] && !n[0]) z = b; else if (n >= 3 && n <= 5) z = 1; else if (n == 9 || n == 11) z = 2; end assign e1 = y != z; assign {e2,e3,e4,e5} = 0; assign o = y;
endmodule
