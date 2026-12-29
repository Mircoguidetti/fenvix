// HBM-ish 1024 bit path, gearbox, reorder buffer, CRC over wide word with function, scrambler
module e4 #(parameter int W = 1024, N = 8)(input logic clk, rst_n, input logic v, input logic [W-1:0] d, input logic [2:0] tag, input logic pop, output logic [W/4-1:0] q, output logic qv, output logic [31:0] crc, output logic [N-1:0] vld, output logic full);
  logic [N-1:0][W-1:0] rob; logic [2:0] rp; logic [1:0] beat; logic [57:0] lfsr;
  function automatic logic [31:0] crc32(input logic [31:0] c, input logic [63:0] x);
    crc32 = c; for (int i = 63; i >= 0; i--) crc32 = {crc32[30:0], 1'b0} ^ ({32{crc32[31] ^ x[i]}} & 32'h04C11DB7); endfunction
  wire [W-1:0] cur = rob[rp];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin vld <= '0; rp <= '0; beat <= '0; crc <= '1; lfsr <= '1; end
    else begin
      if (v && !vld[tag]) begin rob[tag] <= d; vld[tag] <= 1'b1; end
      if (vld[rp] && pop) begin beat <= beat + 2'd1; if (&beat) begin vld[rp] <= 1'b0; rp <= rp + 3'd1; end crc <= crc32(crc, q[63:0] ^ {6'd0, lfsr}); lfsr <= {lfsr[56:0], lfsr[57] ^ lfsr[38]}; end
    end
  assign q = cur[beat * (W/4) +: W/4]; assign qv = vld[rp]; assign full = &vld;
endmodule
