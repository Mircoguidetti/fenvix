// new note rule: position that becomes a number, with parameters; true read partly outside or fully inside?
module k1 #(parameter int STEP = 0)(input logic [3:0] i, input logic [15:0] v, output logic [1:0] y); assign y = v[i*STEP + 15 +: 2]; endmodule
module k2(input logic [3:0] i, input logic [15:0] v, output logic [1:0] y); assign y = v[(i & 4'd0) + 14 +: 2]; endmodule
module k3(input logic [3:0] i, input logic [15:0] d, output logic [1:0] y); logic [16:1] v; assign v = d; assign y = v[(i & 4'd0) + 0 +: 2]; endmodule
module k4(input logic [3:0] i, input logic [15:0] d, output logic [1:0] y); logic [0:15] v; assign v = d; assign y = v[(i & 4'd0) + 15 +: 2]; endmodule
module k5(input logic [3:0] i, input logic [15:0] d, output logic [1:0] y); logic [16:1] v; assign v = d; assign y = v[(i & 4'd0) + 15 +: 2]; endmodule
module k6(input logic [1:0] i, input logic [3:0][7:0] d, output logic [1:0] y); assign y = d[i][(i & 2'd0) + 7 +: 2]; endmodule
module k7(input logic [1:0] i, input logic [7:0] d, output logic [1:0] y); logic [7:0] m [4]; always_comb foreach (m[k]) m[k] = d ^ k; assign y = m[i][(i & 2'd0) + 7 +: 2]; endmodule
module k8(input logic clk, input logic [1:0] i, input logic [7:0] d, output logic [7:0] y); always_ff @(posedge clk) y[(i & 2'd0) + 7 +: 2] <= d[1:0]; endmodule
module k9(input logic clk, input logic [1:0] i, input logic [7:0] d, output logic [2:0] y); logic [7:0] m [3:0]; always_ff @(posedge clk) m[i] <= d; assign y = m[(i - i) + 2][(i & 2'd0) + 6 +: 3]; endmodule
module k10(input logic [1:0] i, input logic [7:0] d, output logic [2:0] y); typedef struct packed {logic [3:0] a; logic [3:0] b;} s; s x; assign x = d; assign y = x.b[(i & 2'd0) + 2 +: 3]; endmodule
module k11(input logic [1:0] i, input logic [7:0] d, output logic y); assign y = d[(i & 2'd0) + 8]; endmodule
module k12(input logic [1:0] i, input logic [7:0] d, output logic [3:0] y); assign y = d[(i & 2'd0) + 1 -: 4]; endmodule
