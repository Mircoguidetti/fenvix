module l_ternary(input clk, input e, input [3:0] d, output [3:0] q, output logic [3:0] p); assign q = e ? d : q; always_ff @(posedge clk) p <= q; endmodule
