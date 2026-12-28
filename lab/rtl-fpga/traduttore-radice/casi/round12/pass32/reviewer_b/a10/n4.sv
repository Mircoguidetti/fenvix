module s(output logic q); assign q=1; endmodule
module n4(input clk, input d, output logic r0, q); logic m='0; s u(.q(m)); initial r0=m; always_ff @(posedge clk) begin r0<=d^r0; q<=m; end endmodule
