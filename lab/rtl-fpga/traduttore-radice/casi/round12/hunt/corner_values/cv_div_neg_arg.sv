module cv_div_neg_arg(input clk, input signed [31:0] a, input m, output logic signed [31:0] q); wire signed [31:0] x = m ? 32'sh8000_0000 : a; assign q = x / -32'sd1; endmodule
