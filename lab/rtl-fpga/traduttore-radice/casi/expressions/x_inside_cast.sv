module x_inside_cast(input clk, input [0:0] a1, output reg q0, output reg q1, output reg q2, output reg q3, output reg q4, output reg q5);
  localparam signed [64:0] P2 = 6'bx01100;
  always @(posedge clk) begin
    q0 <= a1 === (32'd0 & P2); q1 <= a1 === int'(4'bx); q2 <= a1 === int'(4'bx - 4'd1); q3 <= a1 === (int'(4'bx - 4'd1) & 40'd5); q4 <= a1 == int'(4'bx - 4'd1); q5 <= a1 === (65'd0 & P2);
  end
endmodule
