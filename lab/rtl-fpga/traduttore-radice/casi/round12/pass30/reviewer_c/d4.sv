module lf(input clk, input a, input d, input p1 = 1'b0, output logic y1);
 always_latch if (p1) y1 = a;
endmodule
module d4(input clk, input a, input d, output o0); lf u(.clk, .a, .d, .p1(d), .y1(o0)); endmodule
