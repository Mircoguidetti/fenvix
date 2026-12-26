module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:-4] v; logic [7:0] q; logic signed [2:0] k; assign k=3'(i); always_comb begin v=a; v[k]=b[0]; v[-4+j[1:0] +:2]=b[2:1]; y=v; end always_comb begin q=a; q[3'(k+4)]=b[0]; q[j[1:0]+:2]=b[2:1]; r=q; end

endmodule
