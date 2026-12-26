module sc(input [1:0] d, output logic [1:0] a, b); logic signed [1:0] t; assign t = $signed(d);
 always_comb case ($signed(d)) 4'sd3: a = 1; -4'sd1: a = 2; default: a = 0; endcase
 always_comb case (t) 4'sd3: b = 1; -4'sd1: b = 2; default: b = 0; endcase
endmodule

