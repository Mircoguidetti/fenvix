module h1(input logic clk, input logic [7:0] x [4], output logic [7:0] y [4]);
 logic [7:0] h [0:3][0:4]; for (genvar i=0;i<4;i++) begin assign h[i][0]=x[i]; for (genvar j=0;j<4;j++) always_ff @(posedge clk) h[i][j+1] <= h[i][j]; assign y[i]=h[i][4]; end endmodule
module h2(input logic clk, input logic [7:0] x, output logic [7:0] y);
 logic [7:0] h [0:4]; assign h[0]=x; for (genvar j=0;j<4;j++) always_ff @(posedge clk) h[j+1] <= h[j]; assign y=h[4]; endmodule
module h3(input logic clk, input logic [7:0] x, output logic [7:0] y);
 logic [4:0][7:0] h; assign h[0]=x; for (genvar j=0;j<4;j++) always_ff @(posedge clk) h[j+1] <= h[j]; assign y=h[4]; endmodule
module h4(input logic clk, input logic [7:0] x, input logic [2:0] a, output logic [7:0] y);
 logic [7:0] h [0:4]; assign h[0]=x; for (genvar j=0;j<4;j++) always_ff @(posedge clk) h[j+1] <= h[j]; assign y=h[a]; endmodule
module h5(input logic clk, input logic [3:0] x, input logic [2:0] a, output logic [7:0] y);
 logic [7:0] h; assign h[3:0]=x; always_ff @(posedge clk) h[7:4] <= h[3:0]; assign y=h; endmodule
