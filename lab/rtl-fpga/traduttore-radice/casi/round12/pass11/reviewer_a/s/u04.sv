module u04 #(parameter int D = 8)(input clk, rst, input [7:0] s_d, input s_v, output s_r, output logic [7:0] m_d, output m_v, input m_r, output [$clog2(D):0] lvl);
 logic [7:0] q [D]; logic [$clog2(D):0] w, r; assign lvl = w - r; assign s_r = lvl != D; assign m_v = w != r; assign m_d = q[r[$clog2(D)-1:0]];
 always_ff @(posedge clk) if (rst) begin w <= '0; r <= '0; end else begin if (s_v & s_r) begin q[w[$clog2(D)-1:0]] <= s_d; w <= w + 1'd1; end if (m_v & m_r) r <= r + 1'd1; end
 cover property (@(posedge clk) lvl == D); assume property (@(posedge clk) !(s_v && s_d == 8'hee) || 1);
endmodule
