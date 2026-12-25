module st5(input clk, input [9:0] wa, input [255:0] d, input [31:0] be, input we, input [9:0] ra, output logic [255:0] q);
 logic [255:0] m_q [0:511], m_d [0:511];
 always_comb begin m_d = m_q; if (we) for (int b = 0; b < 32; b++) if (be[b]) m_d[wa[8:0]][b*8 +: 8] = d[b*8 +: 8]; end
 always_ff @(posedge clk) begin m_q <= m_d; q <= m_q[ra[8:0]]; end
endmodule
