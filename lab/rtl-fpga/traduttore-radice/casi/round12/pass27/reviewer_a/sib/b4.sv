module b4(input cc, ca, en, output logic [7:0] o); logic q; always_ff @(posedge ca) q <= $past(cc) ^ en; assign o = {8{q}}; endmodule
