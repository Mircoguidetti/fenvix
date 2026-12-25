module lo_unpacked(input clk, input e, f, input [7:0] d, output logic [7:0] y); logic [7:0] m[2]; assign m[1] = {8{e & f}}; always_latch if (m[1][0]) m[0] = d; assign y = m[0]; endmodule
