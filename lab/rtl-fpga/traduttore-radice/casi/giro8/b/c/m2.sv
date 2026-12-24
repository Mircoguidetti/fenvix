module m2(input clk, input a, input [3:0] c, input [7:0] e, output reg [7:0] q0, q1, q2, q3, q4);
  always @(posedge clk) begin
    q0 <= {7'd0, (e > a)};
    q1 <= (e > a) + c;
    q2 <= {7'd0, (e >= a)};
    q3 <= (e < a) + c;
    q4 <= (e > {7'd0, a}) + c;
  end
endmodule
