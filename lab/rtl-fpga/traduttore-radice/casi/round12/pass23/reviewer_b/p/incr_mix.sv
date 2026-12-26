module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin logic [7:0] x; x=a; y=0; if (x++ > b) y[7:0]=x; else y[15:8]=x--; y[31:24]=x; end always_comb begin r=0; if (a>b) begin r[7:0]=a+1; r[31:24]=a+1; end else begin r[15:8]=a+1; r[31:24]=a; end end

endmodule
