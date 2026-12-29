module k6(input clk, input signed [15:0] pos, r, input [3:-13] tap, input signed [2:0] s, output logic o, output logic [2:0] p);
 always_ff @(posedge clk) begin o <= (pos - r >= -13 && pos - r <= 3) ? tap[pos - r] : 1'b0; p <= s; end
endmodule
