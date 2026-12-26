module lf(input clk, input logic p0 = 1'b1, output logic y1);
 initial y1 = p0;
endmodule
module c1(input clk, output o, o2);
 lf u0(.clk, .p0(1'b0), .y1(o));
 lf u1(.clk, .p0(1'b1), .y1(o2));
endmodule
