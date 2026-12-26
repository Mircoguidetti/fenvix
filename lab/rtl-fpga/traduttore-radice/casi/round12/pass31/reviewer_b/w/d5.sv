interface bi; logic [3:0] a = 4'h9; logic [3:0] b = 4'h6; logic v = 1'b1; modport m(output a, input b, v); modport s(input a, output b, v); endinterface
module sl(bi.s i, input [3:0] x); assign i.b = x; endmodule
module d5(input clk, input [3:0] x, output [3:0] y, output [3:0] z, output v, output logic [3:0] k); bi i(); sl s(i, x); assign y=i.a; assign z=i.b; assign v=i.v; initial k=i.a; always_ff @(posedge clk) k<=k+i.b; endmodule
