module top(input clk, rst, input [2:0] bitn, input lane, input set, output [14:0] y);
  logic [2:0][4:0] busy;                                              // 3 lanes of 5 bits, all packed
  always_ff @(posedge clk) if (rst) busy <= '0; else if (set) busy[lane][bitn] <= 1'b1;
  assign y = busy;
endmodule
