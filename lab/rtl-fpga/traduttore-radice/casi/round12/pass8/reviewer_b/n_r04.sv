module t(input clk, input [5:0] n, output logic [39:0] y, output logic [95:0] z); wire [39:0] two=40'd2; assign y=two**n; wire [95:0] tw=96'd2; assign z=tw**n; endmodule
