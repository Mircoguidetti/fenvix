module lf(input clk, input d, input p0 = 1'b1, input p1 = 1'b1, output logic y1);
 always_latch if (p1) y1 = p0;
endmodule
module d5(input clk, input d, output o0); lf u(.clk, .d, .p1(d), .y1(o0)); endmodule
