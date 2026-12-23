module concat_target_overlap(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [3:0] t, u; always @(posedge clk) begin {t, u} <= {u, t} + d; q <= {t, u}; end
endmodule

