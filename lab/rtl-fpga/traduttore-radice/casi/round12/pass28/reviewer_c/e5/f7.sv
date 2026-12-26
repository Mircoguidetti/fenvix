











module f7(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic [7:0] m [2][2]; always_ff @(posedge clk) begin m <= '{0: '{1: a, default: 3}, default: '{default: 8'd9}}; if (n[0]) m[n[1]] <= '{a, ~a}; end assign o = {m[0][n[1]], m[1][n[2]]}; endmodule




