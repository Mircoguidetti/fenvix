interface fi; logic [3:0] v; endinterface
module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); fi f(); assign y = f.v; assign z = d; endmodule
