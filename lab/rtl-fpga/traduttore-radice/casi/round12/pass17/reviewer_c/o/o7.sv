module t(input [127:0] a, input [2:0] s, output logic [31:0] y, z); wire [2:0] w = 3'd3; assign y = a[w*40 +: 32]; assign z = a[s*20 +: 32]; endmodule
