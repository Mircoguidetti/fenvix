// divided clocks by generate with ripple counter, clock mux glitch free, pulse synchroniser, handshake CDC with data
module x06 (input logic clk, input logic clk2, rst_n, sel, input logic [31:0] d, input logic req, output logic ack, output logic [31:0] q, output logic v, output logic [7:0] c, output logic [3:0] dv);
  for (genvar i = 0; i < 4; i++) begin : r if (i == 0) begin always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv[0] <= 0; else dv[0] <= ~dv[0]; end else begin always_ff @(negedge dv[i-1] or negedge rst_n) if (!rst_n) dv[i] <= 0; else dv[i] <= ~dv[i]; end end
  logic [1:0] ea, eb; wire ck = (clk & ea[1]) | (clk2 & eb[1]); always_ff @(negedge clk or negedge rst_n) if (!rst_n) ea <= '0; else ea <= {ea[0], ~sel & ~eb[1]}; always_ff @(negedge clk2 or negedge rst_n) if (!rst_n) eb <= '0; else eb <= {eb[0], sel & ~ea[1]};
  always_ff @(posedge ck or negedge rst_n) if (!rst_n) c <= '0; else c <= c + 1;
  logic t, bz; logic [31:0] h; logic [2:0] s2, s1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 0; h <= '0; s1 <= '0; end else begin s1 <= {s1[1:0], s2[2]}; if (req && !bz) begin t <= ~t; h <= d; end end assign bz = t != s1[2]; assign ack = req && !bz;
  always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) begin s2 <= '0; q <= '0; v <= 0; end else begin s2 <= {s2[1:0], t}; v <= s2[2] ^ s2[1]; if (s2[2] ^ s2[1]) q <= h; end
endmodule
