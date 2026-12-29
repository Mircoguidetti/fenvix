module z1(input logic signed [32:0] f, input logic [31:0] d, output logic [1:0] y, output logic [39:0] i); wire [15:0] v = d[15:0]; assign i = ((f - f) + 40'd15); always_comb if (f == 2 && d[0]) y = v[((f - f) + 40'd15) +: 2]; else y = 0; endmodule
module z2(input logic signed [32:0] f, input logic [31:0] d, output logic [1:0] y); wire [15:0] v = d[15:0]; always_comb if (f == 2) y = v[(f + 40'd13) +: 2]; else y = 0; endmodule
module z3(input logic [3:0] f, input logic [31:0] d, output logic [1:0] y); wire [15:0] v = d[15:0]; always_comb if (f == 15) y = v[f +: 2]; else y = 0; endmodule
module z4(input logic [3:0] f, input logic [31:0] d, output logic [1:0] y); wire [15:0] v = d[15:0]; assign y = v[(f - f) + 15 +: 2]; endmodule
module z5(input logic [31:0] d, output logic [1:0] y); wire [15:0] v = d[15:0]; assign y = v[15 +: 2]; endmodule
module z6(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int P = 15; wire [15:0] v = d[15:0]; assign y = v[(f ^ f) + P +: 2]; endmodule
module z7(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); wire [15:0] v = d[15:0]; logic [3:0] k; assign k = '1; assign y = v[k +: 2]; endmodule
