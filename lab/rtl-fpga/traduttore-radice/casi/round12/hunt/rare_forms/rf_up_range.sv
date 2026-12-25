module rf_up_range(input clk, input [0:7] a, input [2:0] i, output logic [0:7] q, output logic [0:2] r, output logic [2:0] s);
  assign q = {a[i], a[1:7]}; assign r = a[i[1:0] +: 3]; assign s = a[7 - i[1:0] -: 3];
endmodule
