
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 always_comb priority casez (a) 8'b1???????: g=1; 8'b?1??????: g=2; default: g=0; endcase always_comb h=a[7]?1:a[6]?2:0;
endmodule
