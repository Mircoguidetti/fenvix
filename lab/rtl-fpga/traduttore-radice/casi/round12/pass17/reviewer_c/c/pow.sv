module t(input signed [3:0] s, input signed [2:0] n, input [2:0] u, output logic signed [15:0] o, output logic [15:0] p, q); assign o = s ** n; assign p = u ** n; assign q = s ** u; endmodule
