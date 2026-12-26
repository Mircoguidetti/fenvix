module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={16'(a**2),16'(2**i),16'(a**i),8'(sa**2)}; logic [15:0] z; always_comb begin z=1; for(int k=0;k<i;k++) z=z*a; end wire [15:0] s2=16'(sa)*16'(sa); assign r={16'(a*a),16'(1<<i),z,s2[7:0]};

endmodule
