module top(input clk, rst, input [2:0] bitn, input lane, input set, output [14:0] y, e);
  logic [2:0][4:0] busy;                                              // 3 lanes of 5 bits, all packed
  always_ff @(posedge clk) if (rst) busy <= '0; else if (set) busy[lane][bitn] <= 1'b1;
  logic [4:0] b0, b1;
  always_ff @(posedge clk) if (rst) begin b0 <= '0; b1 <= '0; end
    else if (set) begin if (!lane && bitn < 5) b0[bitn] <= 1'b1; if (lane && bitn < 5) b1[bitn] <= 1'b1; end
  assign y = busy; assign e = {5'd0, b1, b0};
endmodule
