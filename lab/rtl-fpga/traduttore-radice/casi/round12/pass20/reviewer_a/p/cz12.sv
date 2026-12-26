
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
assign o = (a[3:0] === 4'bxxxx) ? 5 : a[3:0]; assign e = a[3:0];
endmodule
