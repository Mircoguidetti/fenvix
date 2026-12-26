
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam [3:0] P=4'b1??0; generate if (P==4'b1000) assign g=1; else assign g=2; endgenerate logic z; always_comb casez (a[3:0]) P: z=1; default: z=0; endcase assign h=2;
endmodule
