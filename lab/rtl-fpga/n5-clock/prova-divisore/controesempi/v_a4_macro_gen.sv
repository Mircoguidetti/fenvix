`define DICH_T reg [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  `DICH_T for (genvar i = 0; i < 1; i++) begin : f reg [3:0] t;
    always @(posedge clk) t <= x; assign o1 = t; end
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
endmodule
