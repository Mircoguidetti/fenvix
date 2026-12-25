module t(input clk, input d, input [31:0] e, output q, output [31:0] v);
  logic [31:0] w, x;
  assign q = {31'b0, &w} < ~{31'b0, (x < w)};
  assign v = ~{31'b0, (x < w)} >> 3;
  always_ff @(posedge clk) begin w <= d ? 32'hffffffff : 32'h0; x <= e; end
endmodule
