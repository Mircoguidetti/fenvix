module v1(input logic [3:0][7:0] v, output logic [7:0] y); assign y = 8'(v >> 4); endmodule
module v2(input logic [3:0][7:0] v, output logic [7:0] y); assign y = 8'((v + 32'd5) >> 4) ^ v[1]; endmodule
module v3(input logic [3:0][7:0] v,w, input logic c, output logic [7:0] y); assign y = 8'(((c ? v : w) - w) / 3); endmodule
