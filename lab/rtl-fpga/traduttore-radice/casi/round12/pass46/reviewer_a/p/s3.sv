module s3(input clk, input signed [1:0][7:0] w, input signed [31:0] z, output logic a, b, c, d, output logic [7:0] e);
 always_ff @(posedge clk) begin a <= 32'(w) < 5; b <= 32'(w) < z; c <= 32'(w) / 3 > 0; d <= (32'(w) >>> 3) == z; e <= w[1]; end
endmodule
