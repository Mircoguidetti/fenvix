module t(input signed [3:0] s, input signed [2:0] n, output logic signed [15:0] o, p);
 assign o = s ** n; assign p = (-2) ** n;
endmodule
