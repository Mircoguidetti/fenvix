module t(input clk, input we, re, input [4:0] wa, ra, input [71:0] d, input [8:0] be, output logic [71:0] q, q2, output logic v);
  logic [71:0] m[32]; logic [4:0] rr; logic byp; logic [71:0] dd;
  always_ff @(posedge clk) begin if (we) for (int i = 0; i < 9; i++) if (be[i]) m[wa][8*i+:8] <= d[8*i+:8]; if (re) q <= m[ra]; end
  always_ff @(posedge clk) begin rr <= ra; byp <= we && wa == ra; dd <= d; v <= m[ra][wa] ^ (m[wa] == d); end
  assign q2 = byp ? dd : m[rr];
endmodule
