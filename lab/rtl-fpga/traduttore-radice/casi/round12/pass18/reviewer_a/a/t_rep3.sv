module t_rep3(input clk, input [1:0] a, b, output reg [7:0] y, z);
  localparam [1:0] P = 3, Q = 2;
  always @(posedge clk) begin y = 0; repeat (P + Q) y = y + a; z = 0; repeat (P + 1'b1) z = z + 1; end
endmodule
