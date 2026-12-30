module t(input clk, input signed [2:0][7:0] w, input [7:0] a, output logic [7:0] y, output logic q, r, s, output logic signed [9:0] d);
// signed packed arrays read whole and by element
always_comb begin q = $signed(24'(w)) < 5; r = w < 24'sd5; s = w[1] < 0; d = w[0] + w[2]; y = $signed(w[1]) >>> 2; end
endmodule
