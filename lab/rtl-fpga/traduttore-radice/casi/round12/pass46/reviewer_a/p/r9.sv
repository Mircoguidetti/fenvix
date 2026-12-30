module sub #(parameter W = 16)(input clk, input signed [1:0][W-1:0] w, output logic a, output logic [W-1:0] e);
 always_ff @(posedge clk) begin e <= w[1]; a <= 32'(w) < 5; end
endmodule
module r9(input clk, input signed [1:0][15:0] w, output logic a, b, output logic [15:0] e, output logic [7:0] f);
 sub u(clk, w, a, e); sub #(8) v(clk, w[0], b, f);
endmodule
