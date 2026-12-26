module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [7:0] q; logic v;} s; function automatic s f(logic [7:0] x); return '{q:x+1,v:x[0]}; endfunction s z; assign z=f(a); assign y={z.v,z.q}; assign r={a[0],8'(a+1)};

endmodule
