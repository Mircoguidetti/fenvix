module s7(input clk, input signed [1:0][15:0] w, input signed [39:0] z, output logic a, b, output logic [39:0] c, output logic [15:0] e);
 always_ff @(posedge clk) begin a <= 32'(w) < z; b <= (32'(w) + 1) < 5; c <= 32'(w) * 40'sd3; e <= w[1]; end
endmodule
