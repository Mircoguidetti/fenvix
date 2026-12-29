module s1(input logic signed [2:0] e, input int a, input logic [15:0] d, output logic y, z, output int o); wire [1:16] v = d; wire signed [31:0] i = e - a; assign y = v[e - a]; assign z = v[i]; assign o = i; endmodule
module s2(input logic signed [2:0] e, input int a, input logic [15:0] d, output logic y); wire [1:16] v = d;  assign y = v[e - a];  endmodule
module w8(input longint a, input logic signed [2:0] b, input logic [31:0] d, output logic y, z, output longint o); wire [0:31] v = d; wire signed [63:0] i = 31 - (a + b); assign y = v[31 - (a+b)]; assign z = v[i]; assign o = i; endmodule
