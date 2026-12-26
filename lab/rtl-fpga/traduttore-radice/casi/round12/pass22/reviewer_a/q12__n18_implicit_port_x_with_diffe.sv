// n18 implicit port .x with different width
module sub(input [3:0] a, output [7:0] g); assign g = a; endmodule
module t(input [7:0] a, output logic [7:0] g, h); sub u(.a, .g); assign h = a[3:0]; endmodule
