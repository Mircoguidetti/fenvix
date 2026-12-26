module r13 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
localparam logic signed [3:0] P = -3; localparam logic [3:0][7:0] V = 32'h12345678; wire signed [3:0] p = P ^ 4'(d - d); assign e1 = 0; assign o = {{32{1'b0}}, 32'd6} - 64'({V[3:2] inside {16'h1234}}); 
endmodule
