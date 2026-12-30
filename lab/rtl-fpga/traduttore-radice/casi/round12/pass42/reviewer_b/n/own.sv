module o1(input logic [31:0] a, output logic [3:0][7:0] y); for (genvar i = 0; i < 4; i++) assign y[i] = a[i*8+4 +: 8]; endmodule
module o2(input logic [31:0] a, output logic y, z); for (genvar i = 0; i < 2; i++) begin bit q; always_comb if (a[31+i]) q = 1; else q = 0; end assign y = genblk1[0].q, z = genblk1[1].q; endmodule
module o3(input logic [2:0] a, output bit [3:0] y); for (genvar i = 0; i < 4; i++) begin always_comb if (a[i] == 0) y[i] = 1; else y[i] = 0; end endmodule
module o4(input logic [2:0] a, input logic e, output bit [3:0] y); for (genvar i = 0; i < 4; i++) begin always_comb if (e && a[(i*3)%4] == 0) y[i] = 1; else y[i] = 0; end endmodule
module o5(input logic [7:0] d, input logic clk, output logic [7:0] y [3]); logic [7:0] m [3]; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) m[i] <= d ^ i; assign y = m; endmodule
module o6(input logic [7:0] d, output logic [11:0] y); for (genvar i = 0; i < 4; i++) for (genvar j = 0; j <= i; j++) if (j == i) assign y[i*3 +: 3] = 3'(d[i*2+j +: 3]); endmodule
module o7(input logic [15:0] d, output logic [2:0] z); logic [3:0] v [3]; for (genvar i = 0; i < 4; i++) always_comb v[i] = d[i*4 +: 4]; for (genvar i = 0; i < 3; i++) assign z[i] = v[i][3]; endmodule
