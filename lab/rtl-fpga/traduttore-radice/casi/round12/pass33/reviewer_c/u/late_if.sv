interface fi(input [3:0] d); logic e, g; always_comb begin e <= d[0]; g = e; end endinterface
module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); fi f(d); assign y = {4{f.g}}; assign z = 0; endmodule
