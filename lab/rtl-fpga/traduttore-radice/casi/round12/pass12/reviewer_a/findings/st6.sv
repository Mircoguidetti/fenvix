module st6(input clk, input [9:0] wa, input [255:0] d, bm, input we, input [9:0] ra, output logic [255:0] q);
 logic [255:0] m_q [0:255], m_d [0:255];
 always_comb begin m_d = m_q; if (we) for (int b = 0; b < 256; b++) if (bm[b]) m_d[wa[7:0]][b] = d[b]; end
 always_ff @(posedge clk) begin m_q <= m_d; q <= m_q[ra[7:0]]; end
endmodule
