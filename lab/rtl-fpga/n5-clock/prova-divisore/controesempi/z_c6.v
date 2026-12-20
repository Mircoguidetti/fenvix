// dichiarazione su più righe con commento che contiene ';'
module q(input clk, input c, input [3:0] d, output [3:0] o0, output [3:0] o1);
  reg [3:0] k = 4'd0;
  reg [3:0] t,   // stato; vale 4 dopo c
            u;
  always @(posedge clk) k <= k + 4'd1;
  always @(posedge clk) begin if (c) t <= 4'd4; u <= d; end
  assign o0 = t; assign o1 = k ^ u;
endmodule
