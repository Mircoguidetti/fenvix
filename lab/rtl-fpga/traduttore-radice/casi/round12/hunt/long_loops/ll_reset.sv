module ll_reset(input clk, rst_n, input [6:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:127];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 128; i++) m[i] <= 8'(i ^ 5); q <= 0; end else begin m[a] <= d + q; q <= m[a ^ 7'h11]; end
endmodule
