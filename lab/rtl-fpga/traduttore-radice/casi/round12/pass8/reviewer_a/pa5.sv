module pa5(input clk, input [7:0] a, b, input [31:0] e, output logic [95:0] y); always_ff @(posedge clk) y <= {16'(e), {32{a<b}}, 48'({a, b, e})}; endmodule
