module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic int f(input logic [3:0] x); casez(x) 4'b1???: return 3; 4'b01??: return 2; default: return 1; endcase endfunction genvar g; for(g=0;g<f(9);g++) assign y[g]=1; for(g=0;g<3;g++) assign r[g]=1; assign y[63:3]=0; assign r[63:3]=0;

endmodule
