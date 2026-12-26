
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam logic [3:0] P = 4'b1??0; always_comb casez (a[3:0]) P: o = 1; default: o = 3; endcase assign e = a[3] & !a[0] ? 1 : 3;
endmodule
