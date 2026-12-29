module t(input clk, rst, go, input [31:0] w, output logic [255:0] h, output logic done, output logic [6:0] r);
  localparam bit [31:0] K [16] = '{32'h428a2f98,32'h71374491,32'hb5c0fbcf,32'he9b5dba5,32'h3956c25b,32'h59f111f1,32'h923f82a4,32'hab1c5ed5,32'hd807aa98,32'h12835b01,32'h243185be,32'h550c7dc3,32'h72be5d74,32'h80deb1fe,32'h9bdc06a7,32'hc19bf174};
  function automatic [31:0] ror(input [31:0] x, input int n); return (x >> n) | (x << (32 - n)); endfunction
  logic [31:0] a, b, c, d, e, f, g, i, t1, t2; logic [31:0] ws [16]; wire [31:0] cur = r < 16 ? w : ws[0] + (ror(ws[1], 7) ^ ror(ws[1], 18) ^ ws[1] >> 3) + ws[9] + (ror(ws[14], 17) ^ ror(ws[14], 19) ^ (ws[14] >> 10));
  always_comb begin t1 = i + (ror(e, 6) ^ ror(e, 11) ^ ror(e, 25)) + ((e & f) ^ (~e & g)) + K[r[3:0]] + cur; t2 = (ror(a, 2) ^ ror(a, 13) ^ ror(a, 22)) + ((a & b) ^ (a & c) ^ (b & c)); end
  always_ff @(posedge clk) if (rst | go) begin {a, b, c, d, e, f, g, i} <= 256'h6a09e667_bb67ae85_3c6ef372_a54ff53a_510e527f_9b05688c_1f83d9ab_5be0cd19; r <= 0; done <= 0; end else if (!done) begin {i, g, f, e, d, c, b, a} <= {g, f, e, d + t1, c, b, a, t1 + t2}; r <= r + 1; done <= r == 63; for (int k = 0; k < 15; k++) ws[k] <= ws[k+1]; ws[15] <= cur; end
  assign h = {a, b, c, d, e, f, g, i};
endmodule
