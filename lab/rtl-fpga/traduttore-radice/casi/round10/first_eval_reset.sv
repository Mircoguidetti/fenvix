// a reset active high, already on at the first eval, and a register behind a divided clock
module rst1(input clk, input rst, input [7:0] d, output reg [7:0] q, output reg dv);
  always @(posedge clk or posedge rst) if (rst) dv <= 0; else dv <= ~dv;
  always @(posedge dv or posedge rst) if (rst) q <= 8'h80; else q <= q + d;
endmodule
