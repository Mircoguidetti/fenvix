module k05(input clk, input [7:0] a [4], input [1:0] s, output logic [7:0] y [4], output logic [9:0] sm); // array methods
always_ff @(posedge clk) begin y <= a; sm <= a.sum() with (10'(item)); end endmodule
