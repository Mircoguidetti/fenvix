module c6(input clk, input rst_n, input wr, rd, input [7:0] d, output logic [7:0] q, output full, empty);
  logic [7:0] mem [0:7]; integer wp, rp; reg [31:0] cnt;
  always @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; cnt <= 0; end else begin
   if (wr & !full) begin mem[wp] <= d; wp <= wp == 7 ? 0 : wp + 1; end
   if (rd & !empty) begin q <= mem[rp]; rp <= rp == 7 ? 0 : rp + 1; end
   cnt <= cnt + (wr & !full) - (rd & !empty); end
  assign full = cnt == 8; assign empty = cnt == 0;
endmodule
