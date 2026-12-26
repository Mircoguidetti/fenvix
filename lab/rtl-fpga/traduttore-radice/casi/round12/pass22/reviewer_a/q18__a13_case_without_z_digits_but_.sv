// a13 case without z digits but signed
module t(input [7:0] a, output logic [15:0] g, h); function automatic int f(input signed [3:0] m); case (m) -1: f = 1; 4'd3: f = 2; default: f = 5; endcase endfunction localparam P = f(-1); assign g = P; assign h = 5; endmodule
