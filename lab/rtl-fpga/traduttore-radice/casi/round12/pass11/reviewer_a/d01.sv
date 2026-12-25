module d01s(input [7:0] x, y, output [7:0] q); assign q = x / y; endmodule
module d01(input [7:0] a, output [7:0] o); d01s s(.x(a), .y(a), .q(o)); endmodule
