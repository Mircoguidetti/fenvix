module q1(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int S = 0; wire [15:0] v = d[15:0]; assign y = v[f*S + 14 +: 2]; endmodule
module q2(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int S = 0; wire [15:0] v = d[15:0]; assign y = v[f*S -: 2]; endmodule
module q3(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int S = 0; wire [16:1] v = d[15:0]; assign y = v[f*S +: 2]; endmodule
module q4(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + x ** 2; endmodule
module q5(input logic signed [7:0] x, input logic [7:0] y, output logic [15:0] z); assign z = y + $signed(x ** 2); endmodule
module q6(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int S = 0; wire [15:0] v = d[15:0]; assign y = v[f*S + 40 +: 2]; endmodule
