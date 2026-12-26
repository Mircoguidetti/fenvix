module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [7:0] x; logic [3:0] z;} s; function automatic s f(logic [7:0] q); f.x=q; f.z=q[3:0]+1; endfunction assign y={f(a).x,f(b).z}; assign r={a,4'(b[3:0]+1)};

endmodule
