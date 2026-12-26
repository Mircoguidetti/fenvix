module f3(input clk, c2, input [7:0] d, output logic [7:0] q, r); assign q = clk ? d : 0; assign r = c2 ? 1 : d; endmodule
