module rm_256_128(input clk, input [7:0] wa, input [127:0] d, bm, input we, input [7:0] ra, output logic [127:0] q);
 logic [127:0] m_q [0:255], m_d [0:255];
 always_comb begin m_d = m_q; if (we) for (int b = 0; b < 128; b++) if (bm[b]) m_d[wa][b] = d[b]; end
 always_ff @(posedge clk) begin m_q <= m_d; q <= m_q[ra]; end
endmodule
