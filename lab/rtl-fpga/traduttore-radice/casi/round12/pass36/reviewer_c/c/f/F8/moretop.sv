module u(input logic [3:0] a, output logic [3:0] y); assign y = ~a; endmodule
module unused(input logic x); endmodule
module t(input logic [3:0] a, output logic [3:0] y); u i(a, y); endmodule
