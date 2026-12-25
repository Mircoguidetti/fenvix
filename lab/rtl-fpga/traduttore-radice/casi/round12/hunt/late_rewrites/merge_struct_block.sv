module merge_struct_block(input clk, input c, input [7:0] a, b, output logic [7:0] q, r);
  typedef struct {logic [7:0] x; logic [7:0] y;} p_t;
  p_t p;
  always_ff @(posedge clk) begin
    p.x = c ? a : b; p.y = c ? p.x + 1 : p.x; p.x = c ? p.y : 8'd9; q <= c ? p.x : p.y; r <= c ? p.y : p.x; end
endmodule
