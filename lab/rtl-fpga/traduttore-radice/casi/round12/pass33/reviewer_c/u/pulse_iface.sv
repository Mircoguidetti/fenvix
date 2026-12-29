interface fi(input [3:0] d); logic e; always_comb begin e = 0; if (d[0]) e = 1; end endinterface
module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); fi f(d); always @(posedge f.e) z <= z + 1; assign y = 0; endmodule
