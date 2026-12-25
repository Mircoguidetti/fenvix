module q3(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] n [2]; assign n[0] = -1; assign n[1] = 32'sh80000000; assign o = n[1] / n[0];
endmodule
