module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; always_comb begin v=0; v[7+:2]=a[1:0]; y=v; r={a[0],7'd0}; end

endmodule
