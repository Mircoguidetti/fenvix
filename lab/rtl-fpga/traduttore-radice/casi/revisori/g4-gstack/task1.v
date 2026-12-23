module t(input clk, input rst_n, input a, input [3:0] x, output reg [3:0] q);
  task wr(input [3:0] v); begin q <= v; end endtask
  always @(posedge clk or negedge rst_n) if (!rst_n) wr(4'd5); else if (a) wr(x);
endmodule
