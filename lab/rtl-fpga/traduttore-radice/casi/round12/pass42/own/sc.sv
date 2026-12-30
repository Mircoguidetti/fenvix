module sc1(input signed [31:0] a, input c, output logic [63:0] y, output logic e); typedef logic signed [3:0][7:0] tt; tt v; assign v = a; assign e = v[1] != 1; assign y = 40'(v); endmodule
module sc2(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [3:0][7:0] v [2]; assign v[0] = a; assign v[1] = ~a; assign e = v[c][1] != 1; assign y = 40'(v[c]); endmodule
module sc3(input signed [31:0] a, input c, output logic [63:0] y, output logic e); typedef struct packed {logic signed [3:0][7:0] x; logic k;} st; st v; assign v = {a, c}; assign e = v.x[1] != 1; assign y = longint'(v.x); endmodule
module sc4(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [1:0][1:0][7:0] v; assign v = a; assign e = v[1][c] != 1; assign y = 20'(v); endmodule
module sc5(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [1:0][1:0][7:0] v; assign v = a; assign e = v[1] != 1; assign y = 40'(v); endmodule
module sc6(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [3:0][7:0] v; assign v = a; assign y = 40'(v); assign e = v[1] != 1; endmodule
module sc7(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [3:0][7:0] v; assign v = a; assign e = v[1] != 1; assign y = signed'(v); endmodule
module sc8(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [3:0][7:0] v; assign v = a; assign e = v[1] != 1; assign y = 32'(v); endmodule
module sc9(input signed [31:0] a, input c, output logic [39:0] y, output logic e); typedef logic signed [7:0] s8; s8 [3:0] v; assign v = a; assign e = v[1] != 1; assign y = 40'(v); endmodule
module sd1(input signed [31:0] a, input c, output logic [63:0] y); assign y = 32'(a); endmodule
module sd2(input signed [31:0] a, input c, output logic [63:0] y); logic signed [3:0][7:0] v; assign v = a; assign y = 32'(v); endmodule
module sd3(input signed [31:0] a, input c, output logic [63:0] y); logic signed [3:0][7:0] v; assign v = a; assign y = v; endmodule
module sd4(input signed [31:0] a, input c, output logic [63:0] y, output logic e); logic signed [3:0][7:0] v; assign v = a; assign y = 64'(32'(v)); assign e = 32'(v) < 0; endmodule
