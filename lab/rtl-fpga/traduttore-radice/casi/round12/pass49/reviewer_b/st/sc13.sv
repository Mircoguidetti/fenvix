module sc13(input clk, input signed [3:0] a, input [3:0] b, input signed [11:0] w, output logic signed [11:0] q, output logic signed [11:0] r, output logic [11:0] t); wsc13 u(.x(a), .y(q)); wsc13 v(.x(b), .y(r)); wsc13 x(.x(a + b), .y(t)); endmodule
module wsc13(input signed [7:0] x, output signed [9:0] y); assign y = x * 3; endmodule
