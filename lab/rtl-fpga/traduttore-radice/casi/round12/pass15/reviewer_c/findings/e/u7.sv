module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [1:0][7:0] w; assign w[0] = a; assign o = w[f]; assign o2 = 0;
endmodule
