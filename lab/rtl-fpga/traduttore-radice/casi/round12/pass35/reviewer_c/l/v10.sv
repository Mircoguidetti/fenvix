module t(input clk, input [7:0] a, output logic [7:0] y); wire signed [7:0] s = a; wire [3:0] n = a[3:0]; always @(posedge clk) y <= (s < 0) ? -s : s >>> n[1:0]; endmodule
