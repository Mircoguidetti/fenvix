module t(input clk, input a, input [3:0] x, output reg [3:0] q);
  reg [3:0] m = 4'd3;
  task wr; begin m <= m + x; end endtask
  always @(posedge clk) begin if (a) wr; q <= m; end
endmodule
