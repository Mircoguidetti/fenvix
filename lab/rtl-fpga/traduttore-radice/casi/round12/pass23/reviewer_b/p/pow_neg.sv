module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={16'(2**sa[3:0]), 16'((-2)**i)}; logic signed [15:0] z; always_comb begin z=1; for(int k=0;k<i;k++) z=z*-2; end assign r={16'(1<<a[3:0]&16'hffff)^16'(1<<a[3:0])^16'(1<<sa[3:0]),z};

endmodule
