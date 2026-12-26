module ea3 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic [3:0][7:0] V = 32'h12345678; wire [8'(V >> 4) : 0] w = '1; assign o = $bits(w); assign e1 = o != 8'h67 + 1;
endmodule
