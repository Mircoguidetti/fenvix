// the same, with the reset in a process of its own
module bp(input clk, input rst, input upd, input taken, input [AW-1:0] uidx, input [AW-1:0] ridx, input a2, input [AW-1:0] i2, output pred);
  parameter AW = 10;
  reg [1:0] bht [0:(1<<AW)-1]; integer i;
  initial for (i = 0; i < (1<<AW); i = i + 1) bht[i] = 2'b01;
  always @(posedge clk) if (upd) bht[uidx] <= bht[uidx] + {1'b0,taken};
  always @(posedge clk) if (a2) bht[i2] <= bht[i2] - 1;
  assign pred = bht[ridx][1];
endmodule
