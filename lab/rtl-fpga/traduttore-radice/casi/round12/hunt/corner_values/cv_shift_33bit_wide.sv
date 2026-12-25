module cv_shift_33bit_wide(input clk, input [79:0] a, output logic [79:0] l, r, output logic signed [79:0] s); logic [2:0][63:0] k; assign k[0] = 64'h1_0000_0001; assign k[1] = 64'h2_0000_0020; assign k[2] = 64'h8000_0000_0000_0003;
  assign l = a << k[0]; assign r = a >> k[1]; assign s = $signed(a) >>> k[2];
endmodule
