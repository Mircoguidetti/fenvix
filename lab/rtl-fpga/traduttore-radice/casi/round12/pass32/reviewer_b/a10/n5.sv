module s(output logic q); assign q=1; endmodule
module n5(input clk, input d, output logic q); logic en=0; s u(.q(en)); initial q=en; always_ff @(posedge clk) q<=d&en; endmodule
