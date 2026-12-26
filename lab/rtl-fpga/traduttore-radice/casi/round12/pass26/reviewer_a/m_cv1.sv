module cv1(input clk, input [3:0] a, output logic [3:0] q); covergroup cg @(posedge clk); coverpoint a; endgroup cg c = new; always_ff @(posedge clk) q <= a; endmodule
