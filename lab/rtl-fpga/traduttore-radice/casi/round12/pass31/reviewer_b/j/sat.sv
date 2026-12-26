module sat(input clk, input signed [15:0] a, b, input signed [7:0] c, output logic signed [15:0] s, output logic ov, output logic eq5, output logic mm, output logic [15:0] p, output logic x3, output logic sx);
 logic signed [16:0] t; assign t=a+b; assign ov = t>32767 || t < -32768; assign s = t>32767?16'sh7fff: t < -32768? 16'sh8000 : t[15:0]; assign eq5 = c == -5; assign mm = a == c; assign p = a*c; assign x3 = (a*3)==16'd300; assign sx = ($signed(c)<<<4)+a == 16'sd77;
endmodule
