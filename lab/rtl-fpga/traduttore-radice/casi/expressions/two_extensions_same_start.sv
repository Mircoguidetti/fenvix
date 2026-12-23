module two_extensions_same_start(input clk, input signed [4:0] i5s, input signed i1s, input signed [2:0] i3s, output reg q, output reg r);
  always @(posedge clk) begin q <= ($unsigned((i5s ^ i5s)) < ((i1s < i3s) - 1)); r <= (5'd0 < ((i1s < i3s) - 1)); end
endmodule
