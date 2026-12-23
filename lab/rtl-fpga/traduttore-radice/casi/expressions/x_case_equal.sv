module x_case_equal(input clk, input [0:0] a1, output reg q0, output reg q1, output reg q2, output reg q3);
  localparam signed [64:0] P2 = 6'bx01100;
  always @(posedge clk) begin
    q0 <= a1 === (int'((4'sb0x11 - (33'sh4556fc28 * 5'h1c))) & P2);
    q1 <= a1 === P2; q2 <= a1 === (32'bx & P2); q3 <= a1 === (32'd7 & P2);
  end
endmodule
