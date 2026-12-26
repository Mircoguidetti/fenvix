module b5(input clk, input [2:0] n, i, input [31:0] d, output logic [3:0] y, z, output logic u);
 assign y = d[4*(i + n) +: 4]; wire [15:0][3:0] w = {d, ~d}; assign z = w[i + n]; assign u = d[i + n];
endmodule
