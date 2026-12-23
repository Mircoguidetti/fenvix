module compare_minus_one(input clk, input signed [4:0] i5s, input signed i1s, input signed [2:0] i3s, output reg q, output reg r);
  always @(posedge clk) begin q <= ((i1s < i3s) - 1) > 0; r <= 32'd0 < ((i1s < i3s) - 32'd1); end
endmodule
