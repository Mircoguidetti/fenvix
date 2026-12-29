module lfsr(input logic clk, rst_n, input logic seed_en, input logic [31:0] seed, input logic en, input logic [7:0] ent, output logic [31:0] st, output logic [15:0] crc, input logic [63:0] d, input logic v);
  localparam logic [31:0] C = 32'h80000057; logic [31:0] q, n; always_comb begin n = {q[30:0], 1'b0} ^ ({32{q[31]}} & C) ^ 32'(ent); if (q == 0) n = 32'h1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 32'hdeadbeef; else if (seed_en) q <= seed; else if (en) q <= n; 
  function automatic logic [31:0] perm(logic [31:0] x); for (int i=0;i<32;i++) perm[i] = x[(i*7+3)%32]; endfunction assign st = perm(q);
  function automatic logic [15:0] c16(logic [15:0] c, logic [63:0] x); logic fb; for (int i=63;i>=0;i--) begin fb = c[15] ^ x[i]; c = {c[14:0],1'b0} ^ (fb ? 16'h1021 : 16'h0); end return c; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) crc <= '1; else if (v) crc <= c16(crc, d);
endmodule
