module merge_changed_cond(input clk, input d, input [7:0] a, b, output logic [7:0] q, r, t);
  logic c;
  always_ff @(posedge clk) begin
    q = c ? a : b; r = c ? q : a; c = c ? d : ~d; t = c ? q : r; q = c ? t : 8'd1; end
endmodule
