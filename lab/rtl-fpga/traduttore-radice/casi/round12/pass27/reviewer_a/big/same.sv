module pe(input clk, rst, input [15:0] a, input [2:0] id, input [7:0] k, output logic [15:0] q, output [3:0] y); wire [4:0] p = id * 3; assign y = a[p +: 4] + (k / id) ; always_ff @(posedge clk) if (rst) q <= 0; else q <= q + a[p] + a[id+:8] * k; endmodule
module g(input clk, rst, input [15:0] a, input [7:0] k, output [15:0] o, output [3:0] y); wire [15:0] q [400]; wire [3:0] z [400]; for (genvar i=0;i<400;i++) pe u(clk,rst,a^q[(i+1)%400],3'(i),k,q[i],z[i]);
 assign o=q[7]; assign y = z[3]^z[399]; endmodule
