module r8(input clk, input signed [1:0][15:0] w, input signed [39:0] z, output logic a, b, output logic [39:0] c, output logic [15:0] e);
 always_ff @(posedge clk) begin e <= w[1]; a <= (32'(w) + 40'sd0) < 5; b <= 32'(w) < 5; end
endmodule
