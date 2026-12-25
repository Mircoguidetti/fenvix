module t(input clk, input go, output logic busy, output logic [1:0] st);
 logic [1:0] state = 0; logic idle = 0; always @(posedge clk) if (go) state <= state + 1;
 always @* idle = state == 0; assign busy = ~idle; assign st = state;
endmodule
