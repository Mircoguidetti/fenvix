module g3(input clk, input [4:0] b, input [11:0] c, output reg [7:0] y, output reg [15:0] z);
  task automatic f(input [4:0] b, output [4:0] o); /* verilator no_inline_task */ for (int i = 0; i < 5; i = i + 1) o[i] = b[4-i]; endtask
  task f2(input [11:0] b, output [11:0] o); begin o[11:6] = b[5:0]; o[5:0] = b[11:6]; end endtask
  reg [4:0] t; reg [11:0] u;
  always @(posedge clk) begin f(b, t); y <= {3'd0, t}; f2(c, u); z <= {4'd0, u}; end
endmodule
