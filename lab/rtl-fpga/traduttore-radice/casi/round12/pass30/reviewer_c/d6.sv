module lf(input d, input p1 = 1'b1, output logic y1); always_latch if (p1) y1 = d; endmodule
module d6(input d, input en, output o0); lf u(.d, .p1(en), .y1(o0)); endmodule
