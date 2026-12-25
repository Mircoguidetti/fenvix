module lo_clock_gate(input clk, input e, input [7:0] d, output logic [7:0] q); logic l; logic g; always_latch if (!clk) l = e; assign g = clk & l; always_ff @(posedge g) q <= q + d; endmodule
