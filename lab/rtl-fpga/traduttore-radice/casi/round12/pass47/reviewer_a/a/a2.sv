module t(input clk, input [2:0] wa, wb, ra, rb, input [7:0] d [4], input [3:0] we, input clr, output logic [7:0] q, r, s);
// a queue written with = at places that change, read in the middle, cleared in the middle
logic [7:0] m [7];
always_ff @(posedge clk) begin
  for (int i = 0; i < 4; i++) if (we[i]) m[(wa + i) % 7] = d[i] + m[(wb + i) % 7];
  q <= m[ra];
  if (clr) for (int i = 0; i < 7; i++) m[i] = 8'(i);
  for (int i = 0; i < 4; i++) begin if (i > rb) break; m[wb][i*2 +: 2] = m[wa][1:0] ^ d[i][1:0]; end
  r <= m[rb];
  for (int i = 0; i < 4; i++) begin if (we[i] && m[i][0]) continue; m[(ra + i) & 7] = m[i] + 1; end
  s <= m[ra] ^ m[wa];
end
endmodule
