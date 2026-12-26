// lane 0 of a packed vector, filled bit by bit: the loop is longer than the lane
module top(input clk, input [7:0] a, output logic [14:0] z, output logic [14:0] e);
  logic [2:0][4:0] lane;
  always_ff @(posedge clk) begin
    for (int k = 0; k < 8; k++) lane[1][k] <= a[k];     // lane[0] has 5 bits
  end
  assign z = lane;
  always_ff @(posedge clk) e <= {10'd0, a[4:0]};
endmodule
