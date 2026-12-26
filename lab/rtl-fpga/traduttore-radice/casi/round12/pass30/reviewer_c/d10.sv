module lf(input clk, input p1 = 1'b1, output logic y1); initial y1 = p1; endmodule
module d10(input clk, input d, output o0); lf u(.clk, .p1(d), .y1(o0)); endmodule
