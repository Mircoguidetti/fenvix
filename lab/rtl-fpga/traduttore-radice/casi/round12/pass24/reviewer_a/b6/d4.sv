module d4 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
logic signed [3:0] p; logic [7:0] v, v2; assign p = d[3:0]; assign v = d; wire [255:0] x = {8{32'h9abcdef0}}; assign v2 = v + {4'd0, d[3:0]} * {4'd0, d[3:0]}; assign o = x[v + p ** 2 -: 8]; assign e1 = o != x[v2 -: 8] && v2 > 8;
endmodule
