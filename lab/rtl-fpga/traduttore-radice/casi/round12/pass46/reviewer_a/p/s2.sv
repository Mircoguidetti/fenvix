module s2(input clk, input signed [1:0][15:0] w, input signed [31:0] z, output logic [39:0] a, b, c, output logic d, e);
 always_ff @(posedge clk) begin a <= 32'(w) + ((32'(w) < 5) ? 1 : 0); b <= 40'(32'(w)); c <= 32'(w); d <= (32'(w) + 40'sd1) < 0; e <= 32'(w[1]) < 5; end
endmodule
