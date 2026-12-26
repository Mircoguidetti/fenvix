module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] p,q,s; always_comb begin {>>{p,q,s}}={a,b}; y={p,q,s}; r={a,b[7:4]}; end

endmodule
