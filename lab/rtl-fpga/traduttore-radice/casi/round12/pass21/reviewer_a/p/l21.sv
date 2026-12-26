
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam logic signed [3:0] S=15; always_comb case (a) S: g=1; default: g=0; endcase assign h=a==15;
endmodule
