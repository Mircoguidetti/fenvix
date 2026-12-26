module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; default: return 1; endcase endfunction localparam int T[2]='{f(9),f(1)}; localparam logic [1:0][7:0] U={8'(f(9)),8'd1}; assign y={T[i[0]],U}; assign r={i[0]?32'd1:32'd3,16'h0301};

endmodule
