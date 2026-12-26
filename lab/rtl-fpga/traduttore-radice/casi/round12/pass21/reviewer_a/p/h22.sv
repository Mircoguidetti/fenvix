
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 typedef enum logic [7:0] {A=8'b1???_????,B=8'b01??_????} E; always_comb casez(a) A: g=1; B: g=2; default: g=0; endcase assign h=a[7]?1:a[6]?2:0;
endmodule
