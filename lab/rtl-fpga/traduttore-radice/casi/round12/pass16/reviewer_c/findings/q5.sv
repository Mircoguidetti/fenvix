module q5(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 struct packed {logic signed [31:0] x, y;} n; assign n.x = 32'sh80000000; assign n.y = -1; assign o = n.x / n.y;
endmodule
