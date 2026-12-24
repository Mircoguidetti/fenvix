// branch predictor: 2 bit counters, all "weakly not taken" after the reset
module bp(input clk, input rst_n, input upd, input taken, input [AW-1:0] uidx, input [AW-1:0] ridx, output pred);
  parameter AW = 13;
  reg [1:0] bht [0:(1<<AW)-1]; integer i;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) for (i = 0; i < (1<<AW); i = i + 1) bht[i] <= 2'b01;
    else if (upd) begin
      if (taken && bht[uidx] != 2'b11) bht[uidx] <= bht[uidx] + 2'b01;
      else if (!taken && bht[uidx] != 2'b00) bht[uidx] <= bht[uidx] - 2'b01;
    end
  assign pred = bht[ridx][1];
endmodule
