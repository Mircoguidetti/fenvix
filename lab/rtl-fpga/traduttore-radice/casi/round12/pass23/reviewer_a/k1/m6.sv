//# m6
module t(input clk, input [7:0] a, output logic [31:0] o); logic signed [7:0] x; assign x = a; always_comb case (1'b1) x < -3: o = x * x; x inside {[0:5]}: o = x + 9'sd300; x[0], x[1]: o = {4{x}}; default: o = x >>> 2; endcase endmodule
