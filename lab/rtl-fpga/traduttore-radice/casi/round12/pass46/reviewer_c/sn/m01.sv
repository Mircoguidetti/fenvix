module m01(input clk, input [7:0] x [8], input [2:0] s, output logic [10:0] y, output logic [7:0] z); // unpacked slices and concatenation
logic [7:0] t [4]; always_comb t = x[2:5]; always_ff @(posedge clk) begin y <= t[0] + t[1] + t[2] + t[3]; z <= {x[s][3:0], x[s ^ 1][7:4]}; end endmodule
