module b7(input cc, en, output logic [7:0] o, output logic z); logic l0; always_latch if (!en) l0 = cc; assign z = en ? l0 : 1'b0; assign o = 0; endmodule
