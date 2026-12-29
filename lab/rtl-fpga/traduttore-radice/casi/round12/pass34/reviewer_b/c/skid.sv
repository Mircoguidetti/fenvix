module t #(parameter W=70)(input logic clk, rst_n, s_v, m_r, input logic [W-1:0] s_d, output logic s_r, m_v, output logic [W-1:0] m_d, output logic last);
 typedef struct packed {logic l; logic [W-2:0] d;} beat_t; beat_t b0, b1; logic f0, f1; assign s_r = !f1; assign m_v = f0; assign m_d = b0; assign last = b0.l & f0;
 always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) {f0,f1} <= '0; else unique case ({s_v & s_r, m_v & m_r}) 2'b10: if (f0) begin b1 <= s_d; f1 <= 1; end else begin b0 <= s_d; f0 <= 1; end 2'b01: begin b0 <= b1; f0 <= f1; f1 <= 0; end 2'b11: b0 <= s_d; 2'b00:; endcase end
endmodule
