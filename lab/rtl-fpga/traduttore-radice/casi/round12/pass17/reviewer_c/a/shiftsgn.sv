module t(input signed [7:0] s, input signed [3:0] n, output logic signed [15:0] o, p, q);
 assign o = s >>> n; assign p = s <<< n; assign q = (s >>> 1) + 8'h01;
endmodule
