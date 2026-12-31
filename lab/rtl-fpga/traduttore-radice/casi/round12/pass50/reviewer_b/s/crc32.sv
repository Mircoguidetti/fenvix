module crc32 #(parameter W=SIZE)(input logic clk, rst_n, sop, vld, input logic [W-1:0] d, input logic [$clog2(W/8):0] nb, output logic [31:0] cr);
  function automatic logic [31:0] by(logic [31:0] c, logic [7:0] b); for (int i = 0; i < 8; i++) begin logic f; f = c[31] ^ b[7-i]; c = {c[30:0], 1'b0} ^ ({32{f}} & 32'h04C11DB7); end return c; endfunction
  logic [31:0] n;
  always_comb begin n = sop ? '1 : cr; for (int i = 0; i < W/8; i++) if (i < nb) n = by(n, d[8*i +: 8]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cr <= '1; else if (vld) cr <= n;
endmodule
