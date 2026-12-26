module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [7:0] p; always_comb begin p=sa; p>>>=i; y=p; end assign r=64'(sa)>>i | (sa[7]? ~(64'hffffffffffffffff>>i):0);

endmodule
