module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
wire l = 1; logic q; assign q = l & en; always_ff @(negedge q) o <= o + 1; assign o2 = 0;
endmodule
