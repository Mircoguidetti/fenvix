module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] t; always_comb begin t=a; for(int s=4;s>0;s=s/2) t=t^(t>>s); y=t; end assign r=a^(a>>4)^((a^(a>>4))>>2)^((a^(a>>4)^((a^(a>>4))>>2))>>1);

endmodule
