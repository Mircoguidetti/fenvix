module r6(input clk, input signed [1:0][7:0] w, input signed [31:0] z, output logic [31:0] a, output logic [7:0] e);
 always_ff @(posedge clk) begin e <= w[1]; a <= 32'(w) * z; end
endmodule
