module k1(input logic [31:0] d, input logic [3:0] f, output logic [1:0] y); localparam int STRIDE = 0; wire [15:0] v = d[15:0]; assign y = v[f*STRIDE + 15 +: 2]; endmodule
module z4(input logic [3:0] f, input logic [31:0] d, output logic [1:0] y); wire [15:0] v = d[15:0]; assign y = v[(f - f) + 15 +: 2]; endmodule
