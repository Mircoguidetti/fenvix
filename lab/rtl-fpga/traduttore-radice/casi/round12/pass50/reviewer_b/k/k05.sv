module k05(input logic a, b, rn, we, input logic [2:0] wa, ra, input logic [7:0] d, output logic [7:0] q, r);
  logic [7:0] m [8]; always_ff @(posedge a) if (we) m[wa] <= d; always_ff @(posedge b) q <= m[ra]; always_ff @(negedge b or negedge rn) if (!rn) r <= 0; else r <= r + m[ra] + q;
endmodule
