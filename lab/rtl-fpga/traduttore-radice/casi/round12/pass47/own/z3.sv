module z3(input [9:0] a, output [9:0] o);
 wire [59:0] k20; assign k20 = 60'h0;
 assign o = (({k20, a} < 70'bx1xx00xx) + a);
endmodule
