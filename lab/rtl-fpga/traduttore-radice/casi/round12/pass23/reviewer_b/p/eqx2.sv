module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb begin y=0; if (a[0]===1'bx) y=1; else if (a[1:0]===2'b0x) y=2; case(b) 8'bxxxxxxxx: y=y+16; 8'b0000000x: y=y+32; default: y=y+64; endcase end assign r=64;

endmodule
