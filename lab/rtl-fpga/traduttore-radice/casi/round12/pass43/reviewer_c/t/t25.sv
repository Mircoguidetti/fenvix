module t25(input clk, input [7:0] a, output logic [7:0] y); // logic decl init from expression (classic bug)
 logic [7:0] t = a ^ 8'h55; assign y = t + a; endmodule
