module s1(input clk, input signed [1:0][15:0] w, input signed [31:0] z, output logic a, b, c, d, output logic [39:0] e);
 always_ff @(posedge clk) begin a <= 32'(w) < 5; b <= 32'(w) < z; c <= 32'(w) / 3 > 0; d <= (32'(w) >>> 3) == z; e <= 32'(w) >>> 2; end
endmodule
