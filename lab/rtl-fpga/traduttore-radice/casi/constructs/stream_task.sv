module stream_task(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [11:0] w; task t(input [11:0] x); w = x; endtask always @(posedge clk) begin t({<<{c}}); q <= w; end
endmodule

