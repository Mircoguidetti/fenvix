module g5(input clk, input [36:0] b, input [69:0] c, output reg [39:0] y, output reg [71:0] z);
  task automatic f(input [36:0] b, output [36:0] o); /* verilator no_inline_task */
    for (int i = 0; i < 37; i = i + 1) o[i] = b[36-i];
  endtask
  task automatic g(input [69:0] b, output [69:0] o); /* verilator no_inline_task */ begin
    o[69:40] = b[29:0]; o[39:0] = b[69:30]; end
  endtask
  always @(posedge clk) begin : B reg [36:0] t; reg [69:0] u; f(b, t); y <= {3'd0, t}; g(c, u); z <= {2'd0, u}; end
endmodule
