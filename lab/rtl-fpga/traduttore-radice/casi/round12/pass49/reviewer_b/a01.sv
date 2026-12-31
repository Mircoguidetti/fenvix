//C clk=2
module a01(input clk, input rst_n, input wr, rd, input [15:0] d, output logic [15:0] q, output full, empty, output logic [3:0] cnt);
  logic [15:0] mem [8]; logic [3:0] wp, rp;
  assign full = wp[2:0] == rp[2:0] && wp[3] != rp[3]; assign empty = wp == rp;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin
    if (wr && !full) begin mem[wp[2:0]] <= d; wp <= wp + 1; end
    if (rd && !empty) begin q <= mem[rp[2:0]]; rp <= rp + 1'b1; end end
  assign cnt = wp - rp;
endmodule
