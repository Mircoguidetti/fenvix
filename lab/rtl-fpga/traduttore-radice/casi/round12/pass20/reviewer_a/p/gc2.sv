
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
generate case (3'd2 + 3'd7) 1: assign o = a; 9: assign o = b; default: assign o = 0; endcase endgenerate assign e = b;
endmodule
