module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam W=3; function automatic int f(); int k; k=W; begin int W; W=9; k=k+W; end return k; endfunction assign y=f(); assign r=12;

endmodule
