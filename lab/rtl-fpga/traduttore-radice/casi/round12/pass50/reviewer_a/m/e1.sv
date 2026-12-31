// AXI-stream width converter + byte-enable merge + checksum
module t #(parameter I=8,O=32)(input clk, rst_n, input [I-1:0] s_d, input s_v, s_l, output logic s_r, output logic [O-1:0] m_d, output logic [O/8-1:0] m_k, output logic m_v, m_l, input m_r, output logic [15:0] ck);
 localparam R=O/I; logic [$clog2(R)-1:0] n; logic [16:0] s; assign s_r = !m_v || m_r; always_comb begin s = ck + {8'h0,s_d}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n<='0; m_v<=0; m_l<=0; m_k<='0; ck<='0; end else begin if (m_v&&m_r) begin m_v<=0; m_k<='0; m_l<=0; end if (s_v&&s_r) begin m_d[n*I+:I]<=s_d; m_k[n]<=1; ck <= s[15:0]+16'(s[16]); if (s_l || n==R-1) begin n<='0; m_v<=1; m_l<=s_l; end else n<=n+1'b1; end end
endmodule
