// the usual software reset: the reset of the block is the one from outside together with a register
module F3b_softreset(input logic clk, rst_n, wr, input logic [7:0] d, output logic [7:0] cnt, output logic late);
  logic sw_r; wire rn = rst_n & ~sw_r;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sw_r <= 0; else sw_r <= wr & (d == 8'hA5);
  always_ff @(posedge clk or negedge rn) if (!rn) cnt <= 0; else cnt <= cnt + 8'd1;
  always_ff @(posedge clk or negedge rn) if (!rn) late <= 0; else if (cnt == 8'd20) late <= 1;
endmodule
