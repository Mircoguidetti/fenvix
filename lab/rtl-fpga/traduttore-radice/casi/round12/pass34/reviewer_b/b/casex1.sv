module t(input logic clk, input logic [7:0] a, input logic signed [3:0] s, output logic [3:0] y, z, w, v);
 always_ff @(posedge clk) begin casez (a) 8'b1???_??1?: y<=1; 8'b?1z0_????: y<=2; 8'h0?: y<=3; default: y<=4; endcase
 casex (a) 8'b1x0x_xxxx: z<=1; 8'bxx1x_1xx1: z<=2; default: z<=0; endcase
 case (1'b1) a[0]&a[3]: w<=1; a[1]: w<=2; |a[7:6]: w<=3; default: w<=9; endcase
 case (s) -1: v<=1; 4'sd3: v<=2; 4'b1000: v<=3; default: v<= (s ==? 4'b0?1?) ? 4 : (s !=? 4'b11??) ? 5 : 6; endcase end
endmodule
