module dvc #(parameter W=SIZE)(input logic clk, input logic [W-1:0] a, b, output logic [W-1:0] q, r);
  logic [W-1:0] qq; logic [W:0] rr; always_comb begin rr = '0; for (int i = W-1; i >= 0; i--) begin rr = {rr[W-1:0], a[i]}; if (rr >= {1'b0, b}) begin rr = rr - {1'b0, b}; qq[i] = 1'b1; end else qq[i] = 1'b0; end end always_ff @(posedge clk) begin q <= qq; r <= rr[W-1:0]; end
endmodule
