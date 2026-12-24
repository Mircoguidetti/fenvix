module rs(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] fnx_t_q;
  initial q = 8'd0;
  always @(posedge clk) begin fnx_t_q <= d; q <= fnx_t_q; end
endmodule
