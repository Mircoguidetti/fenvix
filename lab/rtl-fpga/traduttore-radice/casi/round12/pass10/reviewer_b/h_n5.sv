module n5(input clk, input [7:0] b, input op, input [2:0] i, j, w, input [7:0] d, output logic [7:0] q, output logic [1:0] f);
 logic [7:0] rf [8]; always_ff @(posedge clk) rf[w] <= d; localparam [7:0] k = 8'd4; logic [31:0] df;
 always_comb begin q = b / k; df = 32'(rf[i]) - 32'(rf[j]); f = {op, 1'(df >> 31)}; end
endmodule
