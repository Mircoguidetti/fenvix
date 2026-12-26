module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [99:0] f(input logic [99:0] x, input logic [2:0] k); logic [99:0] t; t=x+100'd1; if (k[0]) t=~t; return t-x; endfunction logic [127:0] q; assign q=f({a,w,b,w},i)+128'd0; assign y={q[127:90],q[25:0]}; logic [99:0] z; always_comb begin z={a,w,b,w}; z=z+1; if(i[0]) z=~z; z=z-{a,w,b,w}; end logic [127:0] zz; assign zz=z; assign r={zz[127:90],zz[25:0]};

endmodule
