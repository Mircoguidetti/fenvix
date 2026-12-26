module pk(input clk, input [15:0] a, output logic [31:0] y0, y1, y2, y3, y4);
logic [3:0][1:0] v; assign v = a[7:0];
logic [3:0][0:0] w; assign w = a[3:0];
logic [2:0][3:0] u; assign u = a[11:0];
wire o = a[0]; wire [2:2] z = a[0];
assign y0 = v[5:1]; assign y1 = w[5:1]; assign y2 = u[4:1]; 
assign y3 = z[1 +: 5];
assign y4 = z[4 -: 3];
endmodule
